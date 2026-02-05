//
// SQUtilities.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "SQ.h"
#import "SQUtilities.h"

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

@implementation SQUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [task.defaults integerForKey:kSQVisualDurMSKey];
    stimSetting.contrastScale =  [task.defaults integerForKey:kSQContrastScaleKey];
    stimSetting.contrasts =  [task.defaults integerForKey:kSQNumStimKey];
    stimSetting.maxContrastPC =  [task.defaults floatForKey:kSQMaxContrastPCKey];
    stimSetting.minContrastPC =  [task.defaults floatForKey:kSQMinContrastPCKey];
    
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
    char *idString = "StimQuench Version 2.0";
    
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [task.defaults integerForKey:kLLSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = task.dataController.usingSyntheticDevice;
    [task.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue = [task.defaults integerForKey:kSQBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [task.defaults integerForKey:kSQPreStimMaxMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kSQPreStimMinMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kSQIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [task.defaults integerForKey:kSQIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  task.behaveMonitor.acquireMS;
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kSQTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kSQErrorTimeoutMSKey];
    [task.dataDoc putEvent:@"errorTimeoutMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SQUtilities getStimSetting]];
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

+ (void)resetBlockStatus;
{
    long index;

    blockStatus.blocksDone = blockStatus.repsDoneThisBlock = 0;
    for (index = blockStatus.repsPerBlock = 0; index < blockStatus.numStim; index++) {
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
    
    blockStatus.blockLimit = [task.defaults integerForKey:kSQBlockLimitKey];

    // We need to map the pop-up menu indices to our stimulus constants because the two menus have different entries

    mustReset |= [self longValueChanged:[task.defaults integerForKey:kSQNumStimKey]
                                   oldValue:(long *)&blockStatus.numStim];
    array = [task.defaults arrayForKey:kSQStimulusArrayKey];
    if (blockStatus.numStim > array.count) {                  // in case numStim is greater than num stim.
        blockStatus.numStim = array.count;
        mustReset = YES;
    }
    for (index = blockStatus.repsPerBlock = 0; index < blockStatus.numStim; index++) {
        entryDict = array[index];
        mustReset |= [self floatValueChanged:[entryDict[kSQArrayContrastKey] floatValue]
                                    oldValue:&blockStatus.contrastValuesPC[index]];
        mustReset |= [self floatValueChanged:[entryDict[kSQArrayPowerKey] floatValue]
                                    oldValue:&blockStatus.powerValues[index]];
        mustReset |= [self longValueChanged:[entryDict[kSQArrayRepsKey] intValue]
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
