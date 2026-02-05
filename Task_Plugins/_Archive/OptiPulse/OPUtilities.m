//
//  OPUtilities.m
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "OptiPulse.h"
#import "OPUtilities.h"
#import "OPArrayKeys.h"

NSLock *updateLock = nil;

@implementation OPUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPStimDurMSKey];
    stimSetting.powerScale =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPPowerScaleKey];
    stimSetting.powers =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPPowersKey];
    stimSetting.maxPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kOPMaxPowerMWKey];
    stimSetting.minPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kOPMinPowerMWKey];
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
    char *idString = "OptiPulse Version 1.0";

    [self reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPMaxPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPMinPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kOPAcquireMSKey];
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPRewardedTimeMSKey];
    [task.dataDoc putEvent:@"rewardedLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPRespLimitMSKey];
    [task.dataDoc putEvent:@"responseLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OPUtilities getStimSetting]];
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

//+ (float)randUnitInterval:(long *)idum;
//{
//    int j;
//    long k;
//    static long iy = 0;
//    static long iv[kNTAB];
//    float temp;    
//    
//    if (*idum <= 0 || !iy) {
//        if (-(*idum) < 1)
//            *idum = 1;
//        else *idum = -(*idum);
//        
//        for (j = kNTAB + 7; j >= 0; j--) {
//            k = (*idum) / kIQ;
//            *idum = kIA * (*idum - k * kIQ) - kIR * k;
//            if (*idum < 0)
//                *idum += kIM;
//            if (j < kNTAB)
//                iv[j] = *idum;        
//        }
//        iy = iv[0];    
//    }
//    k = (*idum) / kIQ;
//    *idum = kIA * (*idum - k * kIQ) - kIR *k;
//    
//    if (*idum < 0)
//        *idum += kIM;    
//    j = (int)iy / kNDIV;
//    iy = iv[j];
//    iv[j] = *idum;
//    
//    temp = kAM * iy;
//
//    if (temp > kRNMX)
//        return kRNMX;
//    else
//        return temp;
//}
//
// Check whether the count for an array matches its length, and correct if not

+ (BOOL)setArrayToCount:(StimType)stimType;
{
    long index, count, oldCount;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;
    OPArrayKeys *keys = [[OPArrayKeys alloc] initWithType:stimType];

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
        changeEntry = (stimType == kDelayType) ?
            [NSMutableDictionary dictionaryWithObjectsAndKeys:@10.0f, @"value", nil] :
            [NSMutableDictionary dictionaryWithObjectsAndKeys:@10.0f, @"value", @1L, @"reps", nil];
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
    OPArrayKeys *keys = [[OPArrayKeys alloc] initWithType:stimType];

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
    long index, dIndex, numRepsAllValues, repsDone, maxDelayMS, minDelayMS;
    StimType typeIndex;
    NSArray *theArray;
    NSDictionary *entryDict;
    BOOL mustReset = NO;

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
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kOPVisualStimTypeKey]
                    oldValue:(long *)&blockStatus.visualStimType];
    theArray = [[NSUserDefaults standardUserDefaults] arrayForKey:(blockStatus.visualStimType == kGaborType) ?
                                                kOPGaborArrayKey : kOPLEDArrayKey];
    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults]
            integerForKey:(blockStatus.visualStimType == kGaborType) ?
            kOPContrastsKey : kOPPowersKey] oldValue:(long *)&blockStatus.numVisualStim];
    for (index = numRepsAllValues = 0; index < blockStatus.numVisualStim; index++) {
        entryDict = theArray[index];
        mustReset |= [self floatValueChanged:[entryDict[@"value"] floatValue]
                                    oldValue:&blockStatus.stimValues[index]];
        [self longValueChanged:[entryDict[@"reps"] intValue] oldValue:(long *)&blockStatus.numRepsEachValue[index]];
        numRepsAllValues += blockStatus.numRepsEachValue[index];
    }
    theArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kOPOpticalArrayKey];
    mustReset |= [self longValueChanged:1 + [[NSUserDefaults standardUserDefaults] integerForKey:kOPDelaysKey]
                                    oldValue:(long *)&blockStatus.numDelays];
    maxDelayMS = LONG_MIN;
    minDelayMS = LONG_MAX;
    for (index = 1, blockStatus.delaysMS[0] = 0; index < blockStatus.numDelays; index++) {
        entryDict = theArray[index - 1];
        mustReset |= [self longValueChanged:[entryDict[@"value"] intValue]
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
    blockStatus.repsPerBlock = numRepsAllValues * blockStatus.numDelays;
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kOPBlockLimitKey];

    // The [self reset] will actually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning.
    
    if (mustReset) {
//        [self setArrayValues:blockStatus.visualStimType];
//        [self setArrayValues:kDelayType];
        blockStatus.blocksDone = 0;
    }
    for (index = repsDone = 0; index < blockStatus.numVisualStim; index++) {
        for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
            if (mustReset) {
                blockStatus.repsRemainingEachValue[index][dIndex] = blockStatus.numRepsEachValue[index];
            }
            repsDone += blockStatus.numRepsEachValue[index] - blockStatus.repsRemainingEachValue[index][dIndex];
        }
    }
    blockStatus.repsDoneThisBlock = repsDone;
    if (mustReset) {
        [self reset];                   // request a reset
    }
    [updateLock unlock];
}

@end
