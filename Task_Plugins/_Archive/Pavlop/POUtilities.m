//
// POUtilities.m
//
// Copyright 2017-2025 All rights reserved.
//

#import "PO.h"
#import "POUtilities.h"

#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0

// used in randUnitInterval()
#define kIA                    16807
#define kIM                    2147483647
#define kAM                    (1.0 / kIM)
#define kIQ                    127773
#define kIR                    2836
#define kNTAB                32
#define kNDIV                (1 + (kIM - 1) / kNTAB)
#define kEPS                1.2e-7
#define kRNMX                (1.0 - kEPS)

@implementation POUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [task.defaults integerForKey:kPOVisualDurMSKey];
    stimSetting.contrastScale =  [task.defaults integerForKey:kPOContrastScaleKey];
    stimSetting.contrasts =  [task.defaults integerForKey:kPONumStimKey];
    stimSetting.maxContrastPC =  [task.defaults floatForKey:kPOMaxContrastPCKey];
    stimSetting.minContrastPC =  [task.defaults floatForKey:kPOMinContrastPCKey];
    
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
    char *idString = "Pavlop Version 2.0";
    
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [task.defaults integerForKey:kPOSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = task.dataController.usingSyntheticDevice;
    [task.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue = [task.defaults integerForKey:kPOBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [task.defaults integerForKey:kPOPreStimMaxMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kPOPreStimMinMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kPOIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kPOIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  task.behaveMonitor.acquireMS;
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kPOTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kPOErrorTimeoutMSKey];
    [task.dataDoc putEvent:@"errorTimeoutMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[POUtilities getStimSetting]];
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
    task.resetFlag = NO;
}

+ (void)resetBlockStatus;
{
    blockStatus.blocksDone = blockStatus.repsDoneThisBlock = 0;
    for (long index = blockStatus.repsPerBlock = 0; index < blockStatus.numStim; index++) {
        blockStatus.repsRemainingEachStim[index] = blockStatus.numRepsEachStim[index];
        blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
    }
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

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into the blockStatus structure. If the values have changed, reset the counters.  Update the counters to reflect how
// many trials have been completed.

+ (void)updateBlockStatus;
{
    long index, repsDone;
    NSArray *array;
    NSDictionary *entryDict;
    BOOL mustReset = NO;
    
    blockStatus.blockLimit = [task.defaults integerForKey:kPOBlockLimitKey];

    // We need to map the pop-up menu indices to our stimulus constants because the two menus have different entries

    mustReset |= [self longValueChanged:[task.defaults integerForKey:kPONumStimKey]
                                   oldValue:(long *)&blockStatus.numStim];
    array = [task.defaults arrayForKey:kPOStimulusArrayKey];
    if (blockStatus.numStim > array.count) {                  // in case numStim is greater than num stim.
        blockStatus.numStim = array.count;
        mustReset = YES;
    }
    for (index = blockStatus.repsPerBlock = 0; index < blockStatus.numStim; index++) {
        entryDict = array[index];
        mustReset |= [self floatValueChanged:[entryDict[kPOArrayContrastKey] floatValue]
                                    oldValue:&blockStatus.contrastValuesPC[index]];
        mustReset |= [self floatValueChanged:[entryDict[kPOArrayPowerKey] floatValue]
                                    oldValue:&blockStatus.powerValues[index]];
        mustReset |= [self longValueChanged:[entryDict[kPOArrayRepsKey] intValue]
                                      oldValue:&blockStatus.numRepsEachStim[index]];
        blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
    }

    // The [self reset] would eventually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning, using resetBlockStatus.
    
    if (mustReset) {
        [self resetBlockStatus];                   // reset the block status values
    }
    else {
        for (index = repsDone = 0; index < blockStatus.numStim; index++) {
            repsDone += blockStatus.numRepsEachStim[index] - blockStatus.repsRemainingEachStim[index];
        }
        blockStatus.repsDoneThisBlock = repsDone;
    }
}

@end
