//
// OTUtilities.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "OT.h"
#import "OTUtilities.h"

@implementation OTUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [OTTask.defaults integerForKey:kOTVisualDurMSKey];
    stimSetting.contrastScale =  [OTTask.defaults integerForKey:kOTContrastScaleKey];
    stimSetting.contrasts =  [OTTask.defaults integerForKey:kOTNumStimKey];
    stimSetting.maxContrastPC =  [OTTask.defaults floatForKey:kOTMaxContrastPCKey];
    stimSetting.minContrastPC =  [OTTask.defaults floatForKey:kOTMinContrastPCKey];
    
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
// Version 2.0: Fixed bug on RTs for in LLBehaveMonitor

+ (void)postFileEvents;
{
    long lValue;
    float version = 2.0;
    char *idString = "OptoTrain Version 2.0";
    
    [OTTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [OTTask.dataDoc putEvent:@"version" withData:&version];
    [OTTask.dataDoc putEvent:@"blockStatus" withData:OTTask.pBS];
    lValue = [OTTask.defaults integerForKey:kLLSubjectNumberKey];
    [OTTask.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = OTTask.dataController.usingSyntheticDevice;
    [OTTask.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue = [OTTask.defaults integerForKey:kOTBlockLimitKey];
    [OTTask.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [OTTask.defaults integerForKey:kOTPreStimMaxMSKey];
    [OTTask.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [OTTask.defaults integerForKey:kOTPreStimMinMSKey];
    [OTTask.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [OTTask.defaults integerForKey:kOTIntertrialJitterPCKey];
    [OTTask.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [OTTask.defaults integerForKey:kOTIntertrialJitterPCKey];
    [OTTask.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  OTTask.behaveMonitor.acquireMS;
    [OTTask.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = OTTask.behaveMonitor.reactMS;
    [OTTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [OTTask.defaults integerForKey:kOTTooFastMSKey];
    [OTTask.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    lValue = [OTTask.defaults integerForKey:kOTErrorTimeoutMSKey];
    [OTTask.dataDoc putEvent:@"errorTimeoutMS" withData:&lValue];
    [OTTask.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OTUtilities getStimSetting]];
}

+ (void)requestReset;
{
    if (OTTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        OTTask.resetNeeded = YES;
    }
}

+ (void)reset;
{
    [OTUtilities resetBlockStatus];
    [OTUtilities updateBlockStatus];
    OTTask.trialCounter = 0;
    [OTTask.dataDoc putEvent:@"blockStatus" withData:OTTask.pBS];
    long resetType = 0;
    [OTTask.dataDoc putEvent:@"reset" withData:&resetType];
    OTTask.resetNeeded = NO;
}

+ (void)resetBlockStatus;
{
    OTTask.pBS->blocksDone = OTTask.pBS->repsDoneThisBlock = 0;
    for (long oType = 0; oType < kNumOptoTypes; oType++) {
        for (long index = OTTask.pBS->repsPerBlock = 0; index < OTTask.pBS->numStim; index++) {
            OTTask.pBS->repsRemainingEachStim[oType][index] = OTTask.pBS->numRepsEachStim[oType][index];
            OTTask.pBS->repsPerBlock += OTTask.pBS->numRepsEachStim[oType][index];
        }
    }
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into the blockStatus structure. If the values have changed, reset the counters.  Update the counters to reflect how
// many trials have been completed.

+ (void)updateBlockStatus;
{
    OTTask.pBS->blockLimit = [OTTask.defaults integerForKey:kOTBlockLimitKey];

    // We need to map the pop-up menu indices to our stimulus constants because the two menus have different entries
    BOOL mustReset = NO;
    mustReset |= [self longValueChanged:[OTTask.defaults integerForKey:kOTNumStimKey] oldValue:&OTTask.pBS->numStim];
    mustReset |= [self longValueChanged:[OTTask.defaults integerForKey:kOTOptoTriggerKey]
                                                                    oldValue:&OTTask.pBS->optoTrigger];
    NSArray *array = [OTTask.defaults arrayForKey:kOTStimulusArrayKey];
    if (OTTask.pBS->numStim > array.count) {                  // when numStim is greater than current num stim.
        OTTask.pBS->numStim = array.count;
        mustReset = YES;
    }
    for (long stimIndex = OTTask.pBS->repsPerBlock = 0; stimIndex < OTTask.pBS->numStim; stimIndex++) {
        NSDictionary *entryDict = array[stimIndex];
        mustReset |= [self floatValueChanged:[entryDict[kOTArrayContrastKey] floatValue]
                                    oldValue:&OTTask.pBS->contrastValuesPC[stimIndex]];
        mustReset |= [self floatValueChanged:[entryDict[kOTArrayPowerKey] floatValue]
                                    oldValue:&OTTask.pBS->powerValues[stimIndex]];
        mustReset |= [self longValueChanged:[entryDict[kOTArrayNoOptoRepsKey] intValue]
                                   oldValue:&OTTask.pBS->numRepsEachStim[kNoOptoStim][stimIndex]];
        mustReset |= [self longValueChanged:[entryDict[kOTArrayOptoRepsKey] intValue]
                                   oldValue:&OTTask.pBS->numRepsEachStim[kOptoStim][stimIndex]];
        OTTask.pBS->repsPerBlock += OTTask.pBS->numRepsEachStim[kNoOptoStim][stimIndex];
        OTTask.pBS->repsPerBlock += OTTask.pBS->numRepsEachStim[kOptoStim][stimIndex];
    }

    // The [self reset] would eventually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning, using resetBlockStatus.
    if (mustReset) {
        [self resetBlockStatus];                   // reset the block status values
    }
    else {
        for (long stimIndex = OTTask.pBS->repsDoneThisBlock = 0; stimIndex < OTTask.pBS->numStim; stimIndex++) {
            OTTask.pBS->repsDoneThisBlock += OTTask.pBS->numRepsEachStim[kNoOptoStim][stimIndex] -
                                                OTTask.pBS->repsRemainingEachStim[kNoOptoStim][stimIndex];
            OTTask.pBS->repsDoneThisBlock += OTTask.pBS->numRepsEachStim[kOptoStim][stimIndex] -
                                                OTTask.pBS->repsRemainingEachStim[kOptoStim][stimIndex];
        }
    }
}

@end
