//
// IDMUtilities.m
// IDPhys3
//
// Copyright 2023-2026 All rights reserved.
//

#import "IDMUtilities.h"
#import "IDMLocBias.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMathUtil.h>

#define kRepsKey        @"stepReps"
#define kSizeKey        @"stepSize"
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

NSString *arrayCohKeys[kNumChangeTypes] = {kIDMCohDecStepArrayKey, kIDMCohIncStepArrayKey};
NSString *numCohKeys[kNumChangeTypes] = {kIDMNumCohDecStepsKey, kIDMNumCohIncStepsKey};
NSString *numStepKeys[kNumChangeTypes] = {kIDMNumCohDecStepsKey, kIDMNumCohIncStepsKey};
NSLock *updateLock = nil;

@implementation IDMUtilities

// Check whether the count for an array matches its length, and correct if not
+ (NSArray *)arrayForChangeType:(ChangeType)changeType;
{
    long numSteps;
    NSString *arrayKey;
    NSMutableArray *stepArray;
    
    numSteps = [IDMTask.defaults integerForKey:numCohKeys[changeType]];
    arrayKey = arrayCohKeys[changeType];
    stepArray = [NSMutableArray arrayWithArray:[IDMTask.defaults arrayForKey:arrayKey]];
    long oldNum = stepArray.count;
    if (oldNum > numSteps) {                         // fewer than before, truncate the table
        [stepArray removeObjectsInRange:NSMakeRange(numSteps, oldNum - numSteps)];
    }
    else if (oldNum < numSteps) {                    // more than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:@10.0f, kSizeKey,
                                            @1L, kRepsKey, nil];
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
    [IDMTask.observerKeys removeObserver:IDMTask forKey:arrayKey leaveLocked:YES];
    [IDMTask.defaults setObject:[NSArray arrayWithArray:stepArray] forKey:arrayKey];
    [IDMTask.observerKeys addObserver:IDMTask forKey:arrayKey alreadyLocked:YES];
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
    
    behaviorSetting.intertrialMS =  IDMTask.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = IDMTask.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = IDMTask.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [IDMTask.defaults integerForKey:kIDMFixateMSKey];
    behaviorSetting.responseTimeMS = IDMTask.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = IDMTask.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [IDMTask.defaults integerForKey:kIDMSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [IDMTask.defaults integerForKey:kIDMErrorTimeoutMSKey];
    behaviorSetting.rewardMS = IDMTask.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [IDMTask.defaults floatForKey:kIDMFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [IDMTask.defaults floatForKey:kIDMRespWindowWidthDegKey];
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
    char *idString = "IDPhys3 Version 1.1";
    
    [IDMUtilities reset];
    [IDMTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [IDMTask.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[IDMUtilities getBehaviorSetting]];
    long lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMFixateMSKey];
    [IDMTask.dataDoc putEvent:@"fixateMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMPreStepMSKey];
    [IDMTask.dataDoc putEvent:@"preStepMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMStepMSKey];
    [IDMTask.dataDoc putEvent:@"stepMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMReactMSKey];
    [IDMTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMTargetDelayMSKey];
    [IDMTask.dataDoc putEvent:@"targetDelayMS" withData:&lValue];
    float fValue = IDMTask.stimController.frameRateHz;
    [IDMTask.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    [IDMTask.dataDoc putEvent:@"subjectNumber" withData:&lValue];
}

+ (float)randUnitInterval:(long *)idum;
{
    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;
    
    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1) {
            *idum = 1;
        }
        else {
            *idum = -(*idum);
        }
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0) {
                *idum += kIM;
            }
            if (j < kNTAB) {
                iv[j] = *idum;
            }
        }
        iy = iv[0];
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR * k;
    if (*idum < 0) {
        *idum += kIM;
    }
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    temp = kAM * iy;
    if (temp > kRNMX) {
        return kRNMX;
    }
    else {
        return temp;
    }
}

+ (void)requestReset;
{
    if (IDMTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        IDMTask.resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronoous call from endTrial to ensure it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    IDMTask.pBS->blocksDone = 0;
    switch ([IDMTask.defaults integerForKey:kIDMResetCohStepsKey]) {
        case kDecChange:
        case kIncChange:
            IDMTask.pBS->changeType = [IDMTask.defaults integerForKey:kIDMResetCohStepsKey];
            if (IDMTask.pBS->repsPerBlock[IDMTask.pBS->driftDirType][IDMTask.pBS->changeType] == 0) {
                IDMTask.pBS->driftDirType = (IDMTask.pBS->driftDirType + 1) % kNumDirTypes;
                if (IDMTask.pBS->repsPerBlock[IDMTask.pBS->driftDirType][IDMTask.pBS->changeType] == 0) {
                    IDMTask.pBS->changeType = (IDMTask.pBS->changeType + 1) % kNumChangeTypes;
                }
            }
            break;
        case 3:
            IDMTask.pBS->changeType = rand() % kNumChangeTypes;
            break;
    }
    [IDMUtilities updateBlockStatus];
    [IDMUtilities resetBlockCounters];
    [IDMTask.locBias reset];
    [IDMTask.stimuli newFrozenDots];
    
    [IDMTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDMTask.pBS];
    long lValue = [IDMTask.defaults integerForKey:kIDMPreStepMSKey];
    [IDMTask.dataDoc putEvent:@"preStepMS" withData:&lValue];     // Behavior window needs this
    lValue = [IDMTask.defaults integerForKey:kIDMReactMSKey];
    [IDMTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = 0;
    [IDMTask.dataDoc putEvent:@"reset" withData:&lValue];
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
    TestStim testStim = [IDMTask.defaults integerForKey:kIDMTestStimKey];
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        IDMTask.pBS->numSteps[cIndex] = [IDMTask.defaults integerForKey:numStepKeys[cIndex]];
        NSArray *stepArray = [self arrayForChangeType:cIndex];
        for (long dIndex = 0; dIndex < kNumDirTypes; dIndex++) {
            IDMTask.pBS->repsPerBlock[dIndex][cIndex] = 0;
            for (long sIndex = 0; sIndex < IDMTask.pBS->numSteps[cIndex]; sIndex++) {
                NSDictionary *entryDict = stepArray[sIndex];
                IDMTask.pBS->numRepsEachBlock[dIndex][cIndex][sIndex] = [entryDict[kRepsKey] longValue];
                IDMTask.pBS->repsRemainingInBlock[dIndex][cIndex][sIndex] =
                IDMTask.pBS->numRepsEachBlock[dIndex][cIndex][sIndex];
                long numReps = IDMTask.pBS->numRepsEachBlock[dIndex][cIndex][sIndex];
                switch (testStim) {
                    case kBothStim:
                        IDMTask.pBS->repsPerBlock[dIndex][cIndex] += numReps;
                        break;
                    case kNoNull:
                        if (dIndex == kPrefDir) {
                            IDMTask.pBS->repsPerBlock[kPrefDir][cIndex] += numReps;
                        }
                        break;
                    case kIncPrefDecNull:
                        if ((dIndex == kPrefDir && cIndex == kIncChange) ||
                                                            (dIndex == kNullDir && cIndex == kDecChange)) {
                            IDMTask.pBS->repsPerBlock[dIndex][cIndex] += numReps;
                        }
                        break;
                    case kIncNullDecPref:
                        if ((dIndex == kNullDir && cIndex == kIncChange) || 
                                                            (dIndex == kPrefDir && cIndex == kDecChange)) {
                            IDMTask.pBS->repsPerBlock[dIndex][cIndex] += numReps;
                        }
                        break;
                }
            }
        }
    }
    for (long dIndex = 0; dIndex < kNumDirTypes; dIndex++) {
        for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
            IDMTask.pBS->repsDoneThisBlock[dIndex][cIndex] = 0;
            for (long sIndex = 0; sIndex < IDMTask.pBS->numSteps[cIndex]; sIndex++) {
                IDMTask.pBS->repsDoneThisBlock[dIndex][cIndex] +=
                        IDMTask.pBS->numRepsEachBlock[dIndex][cIndex][sIndex] -
                        IDMTask.pBS->repsRemainingInBlock[dIndex][cIndex][sIndex];
            }
        }
    }
    IDMTask.pBS->changesDone = IDMTask.pBS->driftDirsDone = IDMTask.pBS->instructDone = 0;
    [updateLock unlock];
}

// Get the parameters from user defaults that control which coherences are displayed in a block Use them to load
// the blockStatus structure. If critical values have changed, force a reset. The following are critical:
// base coherences, numbers of steps, values of steps. 
// Note that the number of repetitions of each step are not updated here.  If they change, they will be rolled
// into the blockStatus at the next block boundary or reset.

+ (void)updateBlockStatus;
{
    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }
    IDMTask.pBS->baseValues[kDecChange] = [IDMTask.defaults integerForKey:kIDMDecBaseCohPCKey];
    IDMTask.pBS->baseValues[kIncChange] = [IDMTask.defaults integerForKey:kIDMIncBaseCohPCKey];
    IDMTask.pBS->baseValue = IDMTask.pBS->baseValues[IDMTask.pBS->changeType];
    IDMTask.pBS->blockLimit = [IDMTask.defaults integerForKey:kIDMBlockLimitKey];
    IDMTask.pBS->numInstructTrials = [IDMTask.defaults integerForKey:kIDMInstructTrialsKey];
    for (long changeType = 0; changeType < kNumChangeTypes; changeType++) {
        IDMTask.pBS->numSteps[changeType] = [IDMTask.defaults integerForKey:numStepKeys[changeType]];
        NSArray *stepArray = [self arrayForChangeType:changeType];
        long baseValue = IDMTask.pBS->baseValues[changeType];
        for (long step = 0; step < IDMTask.pBS->numSteps[changeType]; step++) {
            NSDictionary *entryDict = stepArray[step];
            float value = baseValue + [entryDict[kSizeKey] floatValue] * ((changeType == kDecChange) ? -1 : 1);
            IDMTask.pBS->stepValue[changeType][step] = MAX(MIN(value, 100), 0);
        }
        for (long dirType = 0; dirType < kNumDirTypes; dirType++) {
            IDMTask.pBS->repsDoneThisBlock[dirType][changeType] = 0;
            for (long step = 0; step < IDMTask.pBS->numSteps[changeType]; step++) {
                IDMTask.pBS->repsDoneThisBlock[dirType][changeType] +=
                        IDMTask.pBS->numRepsEachBlock[dirType][changeType][step] -
                        IDMTask.pBS->repsRemainingInBlock[dirType][changeType][step];
            }
        }
    }
    [updateLock unlock];
}

@end
