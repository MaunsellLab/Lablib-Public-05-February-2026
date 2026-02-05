//
// IDKUtilities.m
// IDKernel
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDKUtilities.h"
#import "IDKLocBias.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMathUtil.h>

#define kNoiseKey   @"cohNoise"
#define kRepsKey    @"stepReps"
#define kSizeKey    @"stepSize"
#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0

// used in randUnitInterval()
#define kIA         16807
#define kIM         2147483647
#define kAM         (1.0 / kIM)
#define kIQ         127773
#define kIR         2836
#define kNTAB       32
#define kNDIV       (1 + (kIM - 1) / kNTAB)
#define kEPS        1.2e-7
#define kRNMX       (1.0 - kEPS)

NSString *arrayCohKeys[kNumChangeTypes] = {kIDKCohDecStepArrayKey, kIDKCohIncStepArrayKey};
NSString *numCohKeys[kNumChangeTypes] = {kIDKNumCohDecStepsKey, kIDKNumCohIncStepsKey};
NSString *numStepKeys[kNumChangeTypes] = {kIDKNumCohDecStepsKey, kIDKNumCohIncStepsKey};
NSLock *updateLock = nil;

@implementation IDKUtilities

// Check whether the count for an array matches its length, and correct if not
+ (NSArray *)arrayForChangeType:(ChangeType)changeType;
{
    long numSteps;
    NSString *arrayKey;
    NSMutableArray *stepArray;
    
    numSteps = [IDKTask.defaults integerForKey:numCohKeys[changeType]];
    arrayKey = arrayCohKeys[changeType];
    stepArray = [NSMutableArray arrayWithArray:[IDKTask.defaults arrayForKey:arrayKey]];
    long oldNum = stepArray.count;
    if (oldNum > numSteps) {                         // fewer than before, truncate the table
        [stepArray removeObjectsInRange:NSMakeRange(numSteps, oldNum - numSteps)];
    }
    else if (oldNum < numSteps) {                    // more than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:@10.0f, kSizeKey,
                                            @1L, kRepsKey, @YES, kNoiseKey, nil];
        for (long index = oldNum; index < numSteps; index++) {
            [stepArray addObject:changeEntry];
        }
    }
    // We want to keep the steps in ascending order in the array. Sorting is simple, but updating the NSTable is
    // not. If we simply update, we will set off an infinite recursions because task with observe the change to the
    // array and call us again. To succeed, we need to remove task as an observer of the array, update it, forece
    // the corresponding NSTable to reload, and then reassign task as an observer.
    //
    // This works if we reload the data, but we're not allowed to do that on background threads.  If we defer
    // to the main thread, the table doesn't update in the GUI
    NSSortDescriptor *sortDescriptor = [[NSSortDescriptor alloc] initWithKey: @"stepSize" ascending: YES];
    NSArray *sortArray = [NSArray arrayWithObject:sortDescriptor];
    [stepArray sortUsingDescriptors:sortArray];
    [IDKTask.observerKeys removeObserver:IDKTask forKey:arrayKey leaveLocked:YES];
    [IDKTask.defaults setObject:[NSArray arrayWithArray:stepArray] forKey:arrayKey];
    [IDKTask.observerKeys addObserver:IDKTask forKey:arrayKey alreadyLocked:YES];
    return stepArray;
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.intertrialMS =  IDKTask.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = IDKTask.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = IDKTask.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [IDKTask.defaults integerForKey:kIDKFixateMSKey];
    behaviorSetting.responseTimeMS = IDKTask.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = IDKTask.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [IDKTask.defaults integerForKey:kIDKSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [IDKTask.defaults integerForKey:kIDKErrorTimeoutMSKey];
    behaviorSetting.rewardMS = IDKTask.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [IDKTask.defaults floatForKey:kIDKFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [IDKTask.defaults floatForKey:kIDKRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

+ (void)postFileEvents;
{
    char *idString = "IDKernel Version 1.1";
    
    [IDKUtilities reset];
    [IDKTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [IDKTask.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[IDKUtilities getBehaviorSetting]];
    float fValue = IDKTask.stimController.frameRateHz;
    [IDKTask.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
    long lValue = [IDKTask.defaults integerForKey:kIDKFixateMSKey];
    [IDKTask.dataDoc putEvent:@"fixateMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kIDKPreStepMSKey];
    [IDKTask.dataDoc putEvent:@"preStepMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kIDKStepMSKey];
    [IDKTask.dataDoc putEvent:@"stepMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kIDKReactMSKey];
    [IDKTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kIDKTargetDelayMSKey];
    [IDKTask.dataDoc putEvent:@"targetDelayMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kLLSubjectNumberKey];
    [IDKTask.dataDoc putEvent:@"subjectNumber" withData:&lValue];
}

+ (void)requestReset;
{
    if (IDKTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        IDKTask.resetFlag = YES;
    }
}

// Reset all task counters. This is done as a synchronoous call from endTrial to ensure it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    IDKTask.pBS->blocksDone = 0;
    // Reset the inc/dec directions as specified by the user
    long resetType = [IDKTask.defaults integerForKey:kIDKResetCohStepsKey];
    if (resetType == kDecChange || resetType == kIncChange) {
        IDKTask.pBS->changeType = resetType;
    }
    else {
        IDKTask.pBS->changeType = rand() % kNumChangeTypes;
    }
    if (IDKTask.pBS->repsPerBlock[IDKTask.pBS->changeType] == 0) {
        IDKTask.pBS->changeType = (IDKTask.pBS->changeType + 1) % kNumChangeTypes;
    }
    
    [IDKUtilities updateBlockStatus];
    [IDKUtilities resetBlockCounters];
    [IDKTask.locBias reset];
    
    [IDKTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDKTask.pBS];
    long lValue = [IDKTask.defaults integerForKey:kIDKPreStepMSKey];
    [IDKTask.dataDoc putEvent:@"preStepMS" withData:&lValue];     // Behavior window needs this
    lValue = [IDKTask.defaults integerForKey:kIDKStepMSKey];
    [IDKTask.dataDoc putEvent:@"stepMS" withData:&lValue];
    lValue = [IDKTask.defaults integerForKey:kIDKReactMSKey];
    [IDKTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = 0;
    [IDKTask.dataDoc putEvent:@"reset" withData:&lValue];
}

// Reset the repetition counters for coherence when direction changes  (or a reset occurs)
+ (void)resetBlockCounters;
{
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        IDKTask.pBS->numSteps[cIndex] = [IDKTask.defaults integerForKey:numStepKeys[cIndex]];
        NSArray *stepArray = [self arrayForChangeType:cIndex];
        IDKTask.pBS->repsPerBlock[cIndex] = 0;
        for (long sIndex = 0; sIndex < IDKTask.pBS->numSteps[cIndex]; sIndex++) {
            NSDictionary *entryDict = stepArray[sIndex];
            IDKTask.pBS->numRepsEachBlock[cIndex][sIndex] = [entryDict[kRepsKey] longValue];
            IDKTask.pBS->cohNoise[cIndex][sIndex] = [entryDict[kNoiseKey] boolValue];
            IDKTask.pBS->repsRemainingInBlock[cIndex][sIndex] = IDKTask.pBS->numRepsEachBlock[cIndex][sIndex];
            IDKTask.pBS->repsPerBlock[cIndex] += IDKTask.pBS->numRepsEachBlock[cIndex][sIndex];
        }
    }
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        IDKTask.pBS->repsDoneThisBlock[cIndex] = 0;
        for (long sIndex = 0; sIndex < IDKTask.pBS->numSteps[cIndex]; sIndex++) {
            IDKTask.pBS->repsDoneThisBlock[cIndex] += IDKTask.pBS->numRepsEachBlock[cIndex][sIndex] -
                    IDKTask.pBS->repsRemainingInBlock[cIndex][sIndex];
        }
    }
    IDKTask.pBS->changesDone = IDKTask.pBS->instructDone = 0;
    [updateLock unlock];
}

// Get the parameters from user defaults that control which coherences are displayed in a block Use them to load
// the blockStatus structure. If critical values have changed, force a reset. The following are critical:
// base coherences, numbers of steps, values of steps. 
// Note that the number of repetitions of each step are not updated here.  If they change, they will be rolled
// into the blockStatus at the next block boundary or reset.

+ (BOOL)updateBlockStatus;
{
    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return YES;
    }
    IDKTask.pBS->baseCohs[kDecChange] = [IDKTask.defaults integerForKey:kIDKDecBaseCohPCKey];
    IDKTask.pBS->baseCohs[kIncChange] = [IDKTask.defaults integerForKey:kIDKIncBaseCohPCKey];
    IDKTask.pBS->baseCohPC = IDKTask.pBS->baseCohs[IDKTask.pBS->changeType];
    IDKTask.pBS->blockLimit = [IDKTask.defaults integerForKey:kIDKBlockLimitKey];
    IDKTask.pBS->numInstructTrials = [IDKTask.defaults integerForKey:kIDKInstructTrialsKey];
    IDKTask.pBS->cohNoisePC = [IDKTask.defaults integerForKey:kIDKCohNoisePCKey];
    IDKTask.pBS->cohNoiseFrameMS = [IDKTask.defaults integerForKey:kIDKCohNoiseFrameMSKey];
    
    BOOL cohViolation = NO;
    long noisePC = [IDKTask.defaults integerForKey:kIDKCohNoisePCKey];
    for (long changeType = 0; changeType < kNumChangeTypes; changeType++) {
        IDKTask.pBS->numSteps[changeType] = [IDKTask.defaults integerForKey:numStepKeys[changeType]];
        NSArray *stepArray = [self arrayForChangeType:changeType];
        long baseCohPC = IDKTask.pBS->baseCohs[changeType];
        for (long step = 0; step < IDKTask.pBS->numSteps[changeType]; step++) {
            NSDictionary *entryDict = stepArray[step];
            float value = baseCohPC + [entryDict[kSizeKey] floatValue] * ((changeType == kDecChange) ? -1 : 1);
            IDKTask.pBS->stepCohPC[changeType][step] = MAX(MIN(value, 100), 0);
            IDKTask.pBS->cohNoise[changeType][step] = [entryDict[kNoiseKey] boolValue];
            if ([entryDict[kRepsKey] longValue] > 0) {
                if (IDKTask.pBS->cohNoise[changeType][step]) {
                    cohViolation |= (value + noisePC > 100) || (value - noisePC < 0);
                }
                else {
                    cohViolation |= (value > 100) || (value < 0);
                }
            }
        }
    }
    [updateLock unlock];
    if (!cohViolation) {
        [IDKTask.dataDoc putEvent:@"blockStatus" withData:IDKTask.pBS];
    }
    return cohViolation;
}

@end
