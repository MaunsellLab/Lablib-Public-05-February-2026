//
// IDRUtilities.m
// IDReadout
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDRUtilities.h"
#import "IDRLocBias.h"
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

NSString *arrayCohKeys[kNumChangeTypes] = {kIDRCohDecStepArrayKey, kIDRCohIncStepArrayKey};
NSString *numCohKeys[kNumChangeTypes] = {kIDRNumCohDecStepsKey, kIDRNumCohIncStepsKey};
NSString *numStepKeys[kNumChangeTypes] = {kIDRNumCohDecStepsKey, kIDRNumCohIncStepsKey};
NSLock *updateLock = nil;

@implementation IDRUtilities

// Check whether the count for an array matches its length, and correct if not
+ (NSArray *)arrayForChangeType:(ChangeType)changeType;
{
    long numSteps;
    NSString *arrayKey;
    NSMutableArray *stepArray;
    
    numSteps = [IDRTask.defaults integerForKey:numCohKeys[changeType]];
    arrayKey = arrayCohKeys[changeType];
    stepArray = [NSMutableArray arrayWithArray:[IDRTask.defaults arrayForKey:arrayKey]];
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
    [IDRTask.observerKeys removeObserver:IDRTask forKey:arrayKey leaveLocked:YES];
    [IDRTask.defaults setObject:[NSArray arrayWithArray:stepArray] forKey:arrayKey];
    [IDRTask.observerKeys addObserver:IDRTask forKey:arrayKey alreadyLocked:YES];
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
    
    behaviorSetting.intertrialMS =  IDRTask.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = IDRTask.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = IDRTask.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [IDRTask.defaults integerForKey:kIDRFixateMSKey];
    behaviorSetting.responseTimeMS = IDRTask.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = IDRTask.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [IDRTask.defaults integerForKey:kIDRSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [IDRTask.defaults integerForKey:kIDRErrorTimeoutMSKey];
    behaviorSetting.rewardMS = IDRTask.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [IDRTask.defaults floatForKey:kIDRFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [IDRTask.defaults floatForKey:kIDRRespWindowWidthDegKey];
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
    char *idString = "IDReadout Version 1.1";
    
    [IDRUtilities reset];
    [IDRTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [IDRTask.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[IDRUtilities getBehaviorSetting]];
    float fValue = IDRTask.stimController.frameRateHz;
    [IDRTask.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
    long lValue = [IDRTask.defaults integerForKey:kIDRFixateMSKey];
    [IDRTask.dataDoc putEvent:@"fixateMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRProbeDirDegKey];
    [IDRTask.dataDoc putEvent:@"probeDirDeg" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRPrefCohNoisePCKey];
    [IDRTask.dataDoc putEvent:@"prefNoiseCohPC" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRProbeCohNoisePCKey];
    [IDRTask.dataDoc putEvent:@"probeNoiseCohPC" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRPreStepMSKey];
    [IDRTask.dataDoc putEvent:@"preStepMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRStepMSKey];
    [IDRTask.dataDoc putEvent:@"stepMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRReactMSKey];
    [IDRTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRTargetDelayMSKey];
    [IDRTask.dataDoc putEvent:@"targetDelayMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kLLSubjectNumberKey];
    [IDRTask.dataDoc putEvent:@"subjectNumber" withData:&lValue];
}

+ (void)requestReset;
{
    if (IDRTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        IDRTask.resetFlag = YES;
    }
}

// Reset all task counters. This is done as a synchronoous call from endTrial to ensure it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    IDRTask.pBS->blocksDone = 0;
    // Reset the inc/dec directions as specified by the user
    long resetType = [IDRTask.defaults integerForKey:kIDRResetCohStepsKey];
    if (resetType == kDecChange || resetType == kIncChange) {
        IDRTask.pBS->changeType = resetType;
    }
    else {
        IDRTask.pBS->changeType = rand() % kNumChangeTypes;
    }
    if (IDRTask.pBS->repsPerBlock[IDRTask.pBS->changeType] == 0) {
        IDRTask.pBS->changeType = (IDRTask.pBS->changeType + 1) % kNumChangeTypes;
    }
    
    [IDRUtilities updateBlockStatus];
    [IDRUtilities resetBlockCounters];
    [IDRTask.locBias reset];
    
    [IDRTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDRTask.pBS];
    long lValue = [IDRTask.defaults integerForKey:kIDRPreStepMSKey];
    [IDRTask.dataDoc putEvent:@"preStepMS" withData:&lValue];     // Behavior window needs this
    lValue = [IDRTask.defaults integerForKey:kIDRStepMSKey];
    [IDRTask.dataDoc putEvent:@"stepMS" withData:&lValue];
    lValue = [IDRTask.defaults integerForKey:kIDRReactMSKey];
    [IDRTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = 0;
    [IDRTask.dataDoc putEvent:@"reset" withData:&lValue];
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
        IDRTask.pBS->numSteps[cIndex] = [IDRTask.defaults integerForKey:numStepKeys[cIndex]];
        NSArray *stepArray = [self arrayForChangeType:cIndex];
        IDRTask.pBS->repsPerBlock[cIndex] = 0;
        for (long sIndex = 0; sIndex < IDRTask.pBS->numSteps[cIndex]; sIndex++) {
            NSDictionary *entryDict = stepArray[sIndex];
            IDRTask.pBS->numRepsEachBlock[cIndex][sIndex] = [entryDict[kRepsKey] longValue];
            IDRTask.pBS->cohNoise[cIndex][sIndex] = [entryDict[kNoiseKey] boolValue];
            IDRTask.pBS->repsRemainingInBlock[cIndex][sIndex] = IDRTask.pBS->numRepsEachBlock[cIndex][sIndex];
            IDRTask.pBS->repsPerBlock[cIndex] += IDRTask.pBS->numRepsEachBlock[cIndex][sIndex];
        }
    }
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        IDRTask.pBS->repsDoneThisBlock[cIndex] = 0;
        for (long sIndex = 0; sIndex < IDRTask.pBS->numSteps[cIndex]; sIndex++) {
            IDRTask.pBS->repsDoneThisBlock[cIndex] += IDRTask.pBS->numRepsEachBlock[cIndex][sIndex] -
                    IDRTask.pBS->repsRemainingInBlock[cIndex][sIndex];
        }
    }
    IDRTask.pBS->changesDone = IDRTask.pBS->instructDone = 0;
    [updateLock unlock];
}

// Get the parameters from user defaults that control which coherences are displayed in a block. Use them to load
// the blockStatus structure. If critical values have changed, force a reset. The following are critical:
// base coherences, numbers of steps, values of steps. Note that the number of repetitions of each step are not
// updated here. If they change, they will be rolled into the blockStatus at the next block boundary or reset.

+ (BOOL)updateBlockStatus;
{
    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return YES;
    }
    IDRTask.pBS->baseCohs[kDecChange] = [IDRTask.defaults integerForKey:kIDRDecBaseCohPCKey];
    IDRTask.pBS->baseCohs[kIncChange] = [IDRTask.defaults integerForKey:kIDRIncBaseCohPCKey];
    IDRTask.pBS->baseCohPC = IDRTask.pBS->baseCohs[IDRTask.pBS->changeType];
    IDRTask.pBS->blockLimit = [IDRTask.defaults integerForKey:kIDRBlockLimitKey];
    IDRTask.pBS->numInstructTrials = [IDRTask.defaults integerForKey:kIDRInstructTrialsKey];
    IDRTask.pBS->prefCohNoisePC = [IDRTask.defaults integerForKey:kIDRPrefCohNoisePCKey];
    IDRTask.pBS->probeCohNoisePC = [IDRTask.defaults integerForKey:kIDRProbeCohNoisePCKey];
    IDRTask.pBS->cohNoiseFrameMS = [IDRTask.stimuli roundedNoiseFrameMS];
    
    BOOL cohViolation = NO;
    for (long changeType = 0; changeType < kNumChangeTypes; changeType++) {
        IDRTask.pBS->numSteps[changeType] = [IDRTask.defaults integerForKey:numStepKeys[changeType]];
        NSArray *stepArray = [self arrayForChangeType:changeType];
        long baseCohPC = IDRTask.pBS->baseCohs[changeType];
        for (long step = 0; step < IDRTask.pBS->numSteps[changeType]; step++) {
            NSDictionary *entryDict = stepArray[step];
            float stepValue = baseCohPC + [entryDict[kSizeKey] floatValue] * ((changeType == kDecChange) ? -1 : 1);
            IDRTask.pBS->stepCohPC[changeType][step] = MAX(MIN(stepValue, 100), 0);
            IDRTask.pBS->cohNoise[changeType][step] = [entryDict[kNoiseKey] boolValue];
            IDRTask.pBS->numRepsEachBlock[changeType][step] = [entryDict[kRepsKey] longValue];
            if ([entryDict[kRepsKey] longValue] > 0) {
                if (IDRTask.pBS->cohNoise[changeType][step]) {
                    cohViolation |= (baseCohPC - IDRTask.pBS->prefCohNoisePC < 0 || baseCohPC +
                                     IDRTask.pBS->prefCohNoisePC > 100);
                    cohViolation |= (stepValue - IDRTask.pBS->prefCohNoisePC < 0);
                    cohViolation |= (stepValue + IDRTask.pBS->prefCohNoisePC + 4 * IDRTask.pBS->probeCohNoisePC >
                                     100);
                }
                else {
                    cohViolation |= (stepValue > 100) || (stepValue < 0);
                }
            }
        }
    }
    [updateLock unlock];
    [IDRTask.decViolations updateBlockStatus];
    [IDRTask.incViolations updateBlockStatus];
    if (!cohViolation) {
        [IDRTask.dataDoc putEvent:@"blockStatus" withData:IDRTask.pBS];
    }
    return cohViolation;
}

@end
