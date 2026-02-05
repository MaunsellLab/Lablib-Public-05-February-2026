//
//  OPAUtilities.m
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "OPA.h"
#import "OPAUtilities.h"
#import "OPAArrayKeys.h"

#define kArrayDelay0Key     @"delay0"
#define kArrayDelay1Key     @"delay1"
#define kArrayRepKey        @"reps"
#define kArrayValueKey      @"value"

NSLock *updateLock = nil;

@implementation OPAUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAStimDurMSKey];
    stimSetting.powerScale =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAPowerScaleKey];
    stimSetting.powers =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAPowersKey];
    stimSetting.maxPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kOPAMaxPowerMWKey];
    stimSetting.minPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kOPAMinPowerMWKey];
    return &stimSetting;
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

+ (void)postFileEvents;
{
    long lValue;
    char *idString = "OptiPulse2 Version 1.0";

    [self reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPABlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAMaxPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAMinPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAAcquireMSKey];
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPARewardedTimeMSKey];
    [task.dataDoc putEvent:@"rewardedLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPARespLimitMSKey];
    [task.dataDoc putEvent:@"responseLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPATooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OPAUtilities getStimSetting]];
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
    OPAArrayKeys *keys = [[OPAArrayKeys alloc] initWithType:stimType];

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
                                        @1L, kArrayDelay0Key, @1L, kArrayDelay1Key, nil];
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
    OPAArrayKeys *keys = [[OPAArrayKeys alloc] initWithType:stimType];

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
// critical: visual stimulus type; values of active visual contrast/power or delay times;
// number of active visual contrasts/powers or the number of delays; delay values.

+ (void)updateBlockStatus;
{
    long index, dIndex, repsDone, maxDelayMS, minDelayMS;
    StimType typeIndex;
    NSArray *theArray;
    NSDictionary *entryDict;
    BOOL mustReset = NO;
    NSString *delayKeys[kMaxDelays] = {nil, kOPADelay0MSKey, kOPADelay1MSKey};
    NSString *arrayKeys[kMaxDelays] = {kArrayRepKey, kArrayDelay0Key, kArrayDelay1Key};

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
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAVisualStimTypeKey]
                    oldValue:(long *)&blockStatus.visualStimType];
    theArray = [[NSUserDefaults standardUserDefaults] arrayForKey:(blockStatus.visualStimType == kGaborType) ?
                                                kOPAGaborArrayKey : kOPALEDArrayKey];
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults]
            integerForKey:(blockStatus.visualStimType == kGaborType) ?
            kOPAContrastsKey : kOPAPowersKey] oldValue:(long *)&blockStatus.numVisualStim];


    for (long stim = blockStatus.repsPerBlock = 0; stim < blockStatus.numVisualStim; stim++) {
        entryDict = theArray[stim];
        mustReset |= [self floatValueChanged:[entryDict[kArrayValueKey] floatValue]
                                                    oldValue:&blockStatus.stimValues[stim]];
        for (long delay = 0; delay < MIN(kMaxDelays, blockStatus.numDelays); delay++) {
            mustReset |= [self longValueChanged:[entryDict[arrayKeys[delay]] intValue]
                                                    oldValue:(long *)&blockStatus.numRepsEachValue[stim][delay]];
            blockStatus.repsPerBlock += blockStatus.numRepsEachValue[stim][delay];
        }
    }

    mustReset |= [self longValueChanged:1 + [[NSUserDefaults standardUserDefaults] integerForKey:kOPANumDelaysKey]
                                    oldValue:(long *)&blockStatus.numDelays];
    maxDelayMS = LONG_MIN;
    minDelayMS = LONG_MAX;
    for (index = 1, blockStatus.delaysMS[0] = 0; index < MIN(kMaxDelays, blockStatus.numDelays); index++) {
        mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] floatForKey:delayKeys[index]]
                                   oldValue:(long *)&blockStatus.delaysMS[index]];
        maxDelayMS = MAX(maxDelayMS, blockStatus.delaysMS[index]);
        minDelayMS = MIN(minDelayMS, blockStatus.delaysMS[index]);
    }

    // adjust the no-stim delay so that it can't result in trials that are much shorter or longer than stim trials
    // if the stim delays are all very positive or all very negative
    if (blockStatus.numDelays > 1) {
        blockStatus.delaysMS[0] = MAX(blockStatus.delaysMS[0], minDelayMS);
        blockStatus.delaysMS[0] = MIN(blockStatus.delaysMS[0], maxDelayMS);
    }
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kOPABlockLimitKey];

    // The [self reset] will actually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning.
    
    if (mustReset) {
//        [self setArrayValues:blockStatus.visualStimType];
//        [self setArrayValues:kDelayType];
        blockStatus.blocksDone = 0;
    }
    for (long sIndex = repsDone = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
        for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
            if (mustReset) {
                blockStatus.repsRemainingEachValue[sIndex][dIndex] = blockStatus.numRepsEachValue[sIndex][dIndex];
            }
            repsDone += blockStatus.numRepsEachValue[sIndex][dIndex] -
                                            blockStatus.repsRemainingEachValue[sIndex][dIndex];
        }
    }
    blockStatus.repsDoneThisBlock = repsDone;
    if (mustReset) {
        [self reset];                   // request a reset
    }
    [updateLock unlock];
}

@end
