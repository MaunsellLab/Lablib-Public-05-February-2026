//
//  IDUtilities.m
//
//  Copyright (c) 2017-2021 All rights reserved.
//

#import "ID.h"
#import "IDUtilities.h"

#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0

// used in randUnitInterval()
#define kIA                     16807
#define kIM                     2147483647
#define kAM                     (1.0 / kIM)
#define kIQ                     127773
#define kIR                     2836
#define kNTAB                   32
#define kNDIV                   (1 + (kIM - 1) / kNTAB)
#define kEPS                    1.2e-7
#define kRNMX                   (1.0 - kEPS)

//typedef struct ArrayKeys {
//    NSString *arrayKey;
//    NSString *countKey;
//    NSString *maxKey;
//    NSString *minKey;
//    NSString *scaleKey;
//} ArrayKeys;

NSLock *updateLock = nil;

@implementation IDUtilities

// Make that at least on rep of one condition is requested.

+ (void)checkRepCount;
{
    long repCount;
    NSNumber *theValue;
    NSMutableArray *array;
    NSMutableDictionary *stepEntry;

    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kIDStimArrayKey]];
    repCount = 0;
    for (stepEntry in array) {
        theValue = [stepEntry objectForKey:@"reps"];
        repCount += [theValue intValue];
    }
    if (repCount <= 0) {                        // must have at least one rep somewhere
        stepEntry = [NSMutableDictionary dictionaryWithDictionary:[array objectAtIndex:0]];
        [stepEntry setValue:@1 forKey:@"reps"];
        [array replaceObjectAtIndex:0 withObject:stepEntry];
//        [task.observerKeys removeObserver:task forKey:kIDStimArrayKey leaveLocked:YES];
        [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:kIDStimArrayKey];
//        [task.observerKeys addObserver:task forKey:kIDStimArrayKey alreadyLocked:YES];
   }
}

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDStimDurMSKey];
//    stimSetting.powerScale =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDPowerScaleKey];
//    stimSetting.powers =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDPowersKey];
//    stimSetting.maxPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kIDMaxPowerMWKey];
//    stimSetting.minPowerMW =  [[NSUserDefaults standardUserDefaults] floatForKey:kIDMinPowerMWKey];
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
    char *idString = "IncDec Version 1.0";
    
    [self reset];
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDMaxPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDMinPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDIntertrialMS];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kIDAcquireMSKey];
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDRespLimitMSKey];
    [task.dataDoc putEvent:@"responseLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[IDUtilities getStimSetting]];
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (float)randUnitInterval:(long *)idum;
{
    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;    
    
    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1)
            *idum = 1;
        else *idum = -(*idum);
        
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0)
                *idum += kIM;
            if (j < kNTAB)
                iv[j] = *idum;        
        }
        iy = iv[0];    
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR *k;
    
    if (*idum < 0)
        *idum += kIM;    
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    
    temp = kAM * iy;

    if (temp > kRNMX)
        return kRNMX;
    else
        return temp;
}

// Check whether the count for an array matches its length, and correct if not

+ (BOOL)setArrayToCount;
{
    long index, count, oldCount;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;

    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kIDStimArrayKey]];
    oldCount = array.count;
    count = [[NSUserDefaults standardUserDefaults] integerForKey:kIDStepsKey] * 2;

    if (oldCount > count) {                         // fewer than before, truncate the table
        [array removeObjectsInRange:NSMakeRange(count, oldCount - count)];
        [task.observerKeys removeObserver:task forKey:kIDStimArrayKey leaveLocked:YES];
        [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:kIDStimArrayKey];
        [task.observerKeys addObserver:task forKey:kIDStimArrayKey alreadyLocked:YES];
    }
    else if (oldCount < count) {                    // more than before, pad the table
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                                                    @1.0f, @"contrastPC", @0.1f, @"powerMW", @1L, @"reps", nil];
        for (index = oldCount; index < count; index++) {
            [array addObject:changeEntry];
        }
        [task.observerKeys removeObserver:task forKey:kIDStimArrayKey leaveLocked:YES];
        [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:kIDStimArrayKey];
        [task.observerKeys addObserver:task forKey:kIDStimArrayKey alreadyLocked:YES];
    }
    return oldCount != count;
}

// Reload the stimulus table based on updated steps, base, min, max, scaling.
+ (void)setArrayValues;
{
    long index, contrastScale, powerScale, steps, reps, repCount;
    StimType stimType;
    float minContrastPC, maxContrastPC, minPowerMW, maxPowerMW, baseContrastPC;
    float basePowerMW, newContrastIncPC, newContrastDecPC, newPowerIncMW, newPowerDecMW;
    float newContrastPC, newPowerMW, decPowerLimit, incPowerLimit;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry, *previousEntry;

    [IDUtilities setArrayToCount];              // first make sure the array has the correct length
    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kIDStimArrayKey]];
    steps = [[NSUserDefaults standardUserDefaults] integerForKey:kIDStepsKey];
    baseContrastPC = [[NSUserDefaults standardUserDefaults] floatForKey:kIDBaseContrastKey] * 100.0;
    minContrastPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMinContrastPCKey];
    maxContrastPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMaxContrastPCKey];
    contrastScale = [[NSUserDefaults standardUserDefaults] integerForKey:kIDContrastScaleKey];
    basePowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kIDBasePowerMWKey];
    minPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kIDMinPowerMWKey];
    maxPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kIDMaxPowerMWKey];
    powerScale = [[NSUserDefaults standardUserDefaults] integerForKey:kIDPowerScaleKey];
    incPowerLimit = [task.nidaq maximumMWForChannel:0];
    decPowerLimit = -basePowerMW;            // Max neg. Power Step given basepower
    stimType = [[NSUserDefaults standardUserDefaults] integerForKey:kIDStimTypeKey];

    for (index = repCount = 0; index < steps; index++) {
        previousEntry = [array objectAtIndex:(steps - 1 - index)];
        reps = [[previousEntry objectForKey:@"reps"] longValue];
//        reps = 1;                                                   // default reps of 1 until clip checking
        if (steps <= 1) {
            newContrastPC = maxContrastPC;
            newPowerMW = maxPowerMW;
        }
        else {
            newContrastPC = (contrastScale == kLinear) ?
                minContrastPC + index * (maxContrastPC - minContrastPC) / (steps - 1) :
                exp(log(minContrastPC) + index * (log(maxContrastPC) - log(minContrastPC)) / (steps - 1));
            newPowerMW = (powerScale == kLinear) ?
                minPowerMW + index * (maxPowerMW - minPowerMW) / (steps - 1) :
                exp(log(minPowerMW) + index * (log(maxPowerMW) - log(minPowerMW)) / (steps - 1));
        }
        // Check Increment Values, if clipping, force to max and set reps to 0
        if (newContrastPC > 100 - baseContrastPC){
            newContrastIncPC = 100 - baseContrastPC;
//            reps = 0;
        }
        else {
            newContrastIncPC = newContrastPC;
        }
        if (stimType == kProbe){
            newPowerIncMW = maxPowerMW;
        }
        else {
            if (newPowerMW > (incPowerLimit - basePowerMW)){
                newPowerIncMW = (incPowerLimit - basePowerMW);
//                reps = 0;
            }
            else {
                newPowerIncMW = newPowerMW;
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       @(newContrastIncPC), @"contrastPC", @(newPowerIncMW),
                       @"powerMW", @(reps), @"reps", nil];
        [array replaceObjectAtIndex:(steps - 1 - index) withObject:changeEntry];
        repCount += reps;                       // add to the count of reps

        // Set Decrement Values, if clipping force to min and set reps to 0

        previousEntry = [array objectAtIndex:(steps + index)];
        reps = [[previousEntry objectForKey:@"reps"] longValue];
        if (-newContrastPC < -baseContrastPC){
            newContrastDecPC = -baseContrastPC; // ensure minimum Contrast stops at 0
//            reps = 0;
        }
        else {
            newContrastDecPC = -newContrastPC;
        }
        if (stimType == kProbe){
            newPowerDecMW = maxPowerMW;
        }
        else {
            if (-newPowerMW < decPowerLimit){
                newPowerDecMW = decPowerLimit;
//                reps = 0;
            }
            else {
                newPowerDecMW = -newPowerMW;
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       @(newContrastDecPC), @"contrastPC", @(newPowerDecMW), @"powerMW", @(reps), @"reps", nil];
        [array replaceObjectAtIndex:(steps + index) withObject:changeEntry];
        repCount += reps;                       // add to the count of reps
    }
    [self checkRepCount];
    [task.observerKeys removeObserver:task forKey:kIDStimArrayKey leaveLocked:YES];
    [[NSUserDefaults standardUserDefaults] setObject:[NSArray arrayWithArray:array] forKey:kIDStimArrayKey];
    [task.observerKeys addObserver:task forKey:kIDStimArrayKey alreadyLocked:YES];
}


// Get the parameters from user defaults that control which trials are displayed in a block; use them to load
// the blockStatus structure. If critical values have changed, force a reset.  The following are considered
// critical: visual stimulus type; values of active visual contrast/power or delay times;
// number of active visual contrasts/powers or the number of delays; delay values.

+ (void)updateBlockStatus;
    {
    long index, numRepsAllValues, repsDone;
    NSArray *theArray;
    NSDictionary *entryDict;
    BOOL mustReset = NO;
    BlockStatus myBlockStatus;

    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }

    // Always check for mismatch between array length and the count specified, can happen with imported settings
    if ([self setArrayToCount]) {
        [self setArrayValues];
    }
    myBlockStatus = blockStatus;
    theArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kIDStimArrayKey];
    mustReset |= [self longValueChanged:[theArray count]  oldValue:(long *)&myBlockStatus.numStim];
    for (index = numRepsAllValues = 0; index < myBlockStatus.numStim; index++) {
        entryDict = theArray[index];
        mustReset |= [self floatValueChanged:[entryDict[@"contrastPC"] floatValue]
                                    oldValue:&myBlockStatus.stimContrastsPC[index]];
        mustReset |= [self floatValueChanged:[entryDict[@"powerMW"] floatValue]
                                    oldValue:&myBlockStatus.stimPowersMW[index]];
        [self longValueChanged:[entryDict[@"reps"] intValue] oldValue:(long *)&myBlockStatus.numRepsEachValue[index]];
        numRepsAllValues += myBlockStatus.numRepsEachValue[index];
    }

    myBlockStatus.repsPerBlock = numRepsAllValues;
    myBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kIDBlockLimitKey];

    // The [self reset] will actually take care of resetting the myBlockStatus, but it will take some time before
    // it executes.  We need to make sure that myBlockStatus is valid before returning.
    
    if (mustReset) {
        myBlockStatus.blocksDone = 0;
    }
    for (index = repsDone = 0; index < myBlockStatus.numStim; index++) {
        if (mustReset) {
            myBlockStatus.repsRemainingEachValue[index] = myBlockStatus.numRepsEachValue[index];
        }
        repsDone += myBlockStatus.numRepsEachValue[index] - myBlockStatus.repsRemainingEachValue[index];
    }
    myBlockStatus.repsDoneThisBlock = repsDone;
    blockStatus = myBlockStatus;
    if (mustReset) {
        [self reset];                   // request a reset
    }
    [updateLock unlock];
    }

@end
