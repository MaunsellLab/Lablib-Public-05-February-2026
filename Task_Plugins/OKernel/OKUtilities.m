//
// OKUtilities.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "OK.h"
#import "OKUtilities.h"
#import "OKArrayKeys.h"

#define kArrayOptoRepsKey   @"optoReps"
#define kArrayRepKey        @"reps"
#define kArrayValueKey      @"value"

NSLock *updateLock = nil;

@implementation OKUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOKStimDurMSKey];
    stimSetting.powerScale = [[NSUserDefaults standardUserDefaults] integerForKey:kOKPowerScaleKey];
    stimSetting.powers =  [[NSUserDefaults standardUserDefaults] integerForKey:kOKPowersKey];
    stimSetting.maxPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kOKMaxPowerMWKey];
    stimSetting.minPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kOKMinPowerMWKey];
    return &stimSetting;
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

// Version 1: Included version string, corrected error where voltages rather than powers were posted.
// Version 1.1: Added opto contrast setting to trialDesc
// Version 2.0: Fixed bug on RTs for in LLBehavMonitor

+ (void)postFileEvents;
{
    long lValue;
    float version = 2.0;
    char *idString = "OKernel Version 2.0";

    [self reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOKBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOKPreStimMaxMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOKPreStimMinMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  task.behaveMonitor.intertrialMS;
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  task.behaveMonitor.intertrialJitterPC;
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  task.behaveMonitor.acquireMS;
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOKRespLimitMSKey];
    [task.dataDoc putEvent:@"responseLimitMS" withData:&lValue];
    lValue = task.behaveMonitor.tooFastMS;
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OKUtilities getStimSetting]];
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        task.resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

// Check whether the count for an array matches its length, and correct if not

+ (BOOL)setArrayToCount:(StimType)stimType;
{
    long index, count, oldCount;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;
    OKArrayKeys *keys = [[OKArrayKeys alloc] initWithType:stimType];

    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:keys.arrayKey]];
    oldCount = array.count;
    count = [[NSUserDefaults standardUserDefaults] integerForKey:keys.countKey];
    if (oldCount > count) {                         // fewer than before, truncate the table
        [array removeObjectsInRange:NSMakeRange(count, oldCount - count)];
        [task.observerKeys removeObserver:task forKey:keys.arrayKey leaveLocked:YES];
        [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:keys.arrayKey];
        [task.observerKeys addObserver:task forKey:keys.arrayKey alreadyLocked:YES];
    }
    else if (oldCount < count) {                    // more than before, pad the table
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:@10.0f, kArrayValueKey, @1L, kArrayRepKey,
                                        @1L, kArrayOptoRepsKey, nil];
        for (index = oldCount; index < count; index++) {
            [array addObject:changeEntry];
        }
        [task.observerKeys removeObserver:task forKey:keys.arrayKey leaveLocked:YES];
        [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:keys.arrayKey];
        [task.observerKeys addObserver:task forKey:keys.arrayKey alreadyLocked:YES];
    }
    return oldCount != count;
}

+ (void)setArrayValues:(StimType)stimType;
{
    long index, scale;
    float minValue, maxValue, newValue, logMinPower;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;
    OKArrayKeys *keys = [[OKArrayKeys alloc] initWithType:stimType];

    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:keys.arrayKey]];
    minValue = [[NSUserDefaults standardUserDefaults] floatForKey:keys.minKey];
    maxValue = [[NSUserDefaults standardUserDefaults] floatForKey:keys.maxKey];
    scale = (keys.scaleKey == nil) ? kLinear : [[NSUserDefaults standardUserDefaults] integerForKey:keys.scaleKey];
    for (index = 0; index < array.count; index++) {
        if (array.count <= 1) {
            newValue = minValue;
        }
        else {
            if (scale == kLinear) {
                newValue = minValue + index * (maxValue - minValue) / (array.count - 1);
            }
            else if (scale == kLogarithmic) {
                logMinPower = log(minValue);
                newValue = exp(logMinPower + index * (log(maxValue) - logMinPower) / (array.count - 1));
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:array[index]];
        changeEntry[@"value"] = @(newValue);
        array[index] = changeEntry;
    }
    [task.observerKeys removeObserver:task forKey:keys.arrayKey leaveLocked:YES];
    [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:keys.arrayKey];
    [task.observerKeys addObserver:task forKey:keys.arrayKey alreadyLocked:YES];
}

// Get the parameters from user defaults that control which trials are displayed in a block; use them to load
// the blockStatus structure. If critical values have changed, force a reset.  The following are considered
// critical: visual stimulus type; values of active visual contrast/power or delay times,
// number of active visual contrasts/powers or the number of delays; delay values.

+ (void)updateBlockStatus;
{
    long repsDone;
    StimType typeIndex;
    NSArray *theArray;
    NSDictionary *entryDict;
    BOOL mustReset = NO;
    NSString *arrayKeys[kMaxOptoType] = {kArrayRepKey, kArrayOptoRepsKey};

    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }
    // Always check for mismatch between array length and the count specified, can happen with imported settings
    for (typeIndex = kGaborType; typeIndex < kStimTypes; typeIndex++) {
        if ([self setArrayToCount:typeIndex]) {
            [self setArrayValues:typeIndex];
        }
    }
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kOKVisualStimTypeKey]
                    oldValue:(long *)&blockStatus.visualStimType];
    theArray = [[NSUserDefaults standardUserDefaults] arrayForKey:(blockStatus.visualStimType == kGaborType) ?
                                                kOKGaborArrayKey : kOKLEDArrayKey];
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults]
            integerForKey:(blockStatus.visualStimType == kGaborType) ?
            kOKContrastsKey : kOKPowersKey] oldValue:(long *)&blockStatus.numVisualStim];

    for (long stim = blockStatus.repsPerBlock = 0; stim < blockStatus.numVisualStim; stim++) {
        entryDict = theArray[stim];
        mustReset |= [self floatValueChanged:[entryDict[kArrayValueKey] floatValue]
                                                    oldValue:&blockStatus.stimValues[stim]];
        for (long oIndex = 0; oIndex < kMaxOptoType; oIndex++) {
            mustReset |= [self longValueChanged:[entryDict[arrayKeys[oIndex]] intValue]
                                       oldValue:(long *)&blockStatus.numRepsEachValue[stim][oIndex]];
            blockStatus.repsPerBlock += blockStatus.numRepsEachValue[stim][oIndex];
        }
    }
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kOKBlockLimitKey];

    // The [self reset] will actually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning.
    if (mustReset) {
        blockStatus.blocksDone = 0;
    }
    for (long sIndex = repsDone = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
        if (mustReset) {
            for (long oIndex = 0; oIndex < kMaxOptoType; oIndex++) {
                blockStatus.repsRemainingEachValue[sIndex][oIndex] = blockStatus.numRepsEachValue[sIndex][oIndex];
            }
        }
        for (long oIndex = 0; oIndex < kMaxOptoType; oIndex++) {
            repsDone += blockStatus.numRepsEachValue[sIndex][oIndex] -
                                                                blockStatus.repsRemainingEachValue[sIndex][oIndex];
        }
    }
    blockStatus.repsDoneThisBlock = repsDone;
    if (mustReset) {
        [self reset];                   // request a reset
    }
    [updateLock unlock];
}

@end
