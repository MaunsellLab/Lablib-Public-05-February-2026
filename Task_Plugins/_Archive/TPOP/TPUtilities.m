//
//  TPUtilities.m
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "TP.h"
#import "TPUtilities.h"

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

@implementation TPUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPStimDurMSKey];
    stimSetting.contrastScale =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPContrastScaleKey];
    stimSetting.contrasts =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPContrastsKey];
    stimSetting.maxContrastPC =  [[NSUserDefaults standardUserDefaults] floatForKey:kTPMaxContrastPCKey];
    stimSetting.minContrastPC =  [[NSUserDefaults standardUserDefaults] floatForKey:kTPMinContrastPCKey];
    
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
    char *idString = "TPOP Version 1.0";
    
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = task.dataController.usingSyntheticDevice;
    [task.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPBlockLimitKey];
    [task.dataDoc putEvent:@"blockLimit" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPMaxPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPMinPreStimMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPIntertrialJitterPCKey];
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kTPAcquireMSKey];
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPRespLimitMSKey];
    [task.dataDoc putEvent:@"responseLimitMS" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPTooFastMSKey];
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[TPUtilities getStimSetting]];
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
    long index, repsDone;

    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
    for (index = repsDone = 0; index < blockStatus.numStim; index++) {
        blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
        blockStatus.repsRemainingEachStim[0][index] = blockStatus.numRepsEachStim[index];
        repsDone += blockStatus.numRepsEachStim[index] - blockStatus.repsRemainingEachStim[0][index];
        if (blockStatus.probeStimType == kNoProbe) {
            blockStatus.repsRemainingEachStim[1][index] = 0;
        }
        else {
            blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
            blockStatus.repsRemainingEachStim[1][index] = blockStatus.numRepsEachStim[index];
            repsDone += blockStatus.numRepsEachStim[index] - blockStatus.repsRemainingEachStim[1][index];
        }
    }
    blockStatus.repsDoneThisBlock = repsDone;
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
    long index, repsDone, oldValue, menuIndex;
    NSArray *array;
    NSDictionary *entryDict;
    BOOL mustReset = NO;
    
    blockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kTPBlockLimitKey];   // change doesn't require reset

    // We need to map the pop-up menu indices to our stimulus constants because the two menus have different entries

    oldValue = blockStatus.primaryStimType;
    blockStatus.primaryStimType = [[NSUserDefaults standardUserDefaults] integerForKey:kTPPrimaryStimulusKey] + kVisual;
    mustReset |= (oldValue != blockStatus.primaryStimType);
    oldValue = blockStatus.probeStimType;
    menuIndex = [[NSUserDefaults standardUserDefaults] integerForKey:kTPProbeStimulusKey];
    blockStatus.probeStimType = menuIndex + ((menuIndex == 0) ? 0 : kVisual);
    mustReset |= (oldValue != blockStatus.probeStimType);

    if (blockStatus.primaryStimType == kVisual) {
        mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kTPContrastsKey]
                                   oldValue:(long *)&blockStatus.numStim];
        array = [[NSUserDefaults standardUserDefaults] arrayForKey:kTPVisualArrayKey];
    }
    else {
        mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kTPPowersKey]
                                   oldValue:(long *)&blockStatus.numStim];
        array = [[NSUserDefaults standardUserDefaults] arrayForKey:kTP1PArrayKey];
    }
    blockStatus.numStim = MIN(blockStatus.numStim, [array count]);  // in case numStim is greater than num stim.
    for (index = blockStatus.repsPerBlock = 0; index < blockStatus.numStim; index++) {
        entryDict = array[index];
        mustReset |= [self floatValueChanged:[entryDict[kTPArrayValueKey] floatValue]
                                      oldValue:&blockStatus.stimValues[index]];
        mustReset |= [self longValueChanged:[entryDict[kTPArrayRepsKey] intValue]
                                      oldValue:&blockStatus.numRepsEachStim[index]];
        blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
        if (blockStatus.probeStimType != kNoProbe) {
            blockStatus.repsPerBlock += blockStatus.numRepsEachStim[index];
        }
    }

    // The [self reset] would eventually take care of resetting the blockStatus, but it will take some time before
    // it executes.  We need to make sure that blockStatus is valid before returning, using resetBlockStatus.
    
    if (mustReset) {
        [self resetBlockStatus];                   // reset the block status values
    }
    else {
        for (index = repsDone = 0; index < blockStatus.numStim; index++) {
            repsDone += blockStatus.numRepsEachStim[index] - blockStatus.repsRemainingEachStim[0][index];
            if (blockStatus.probeStimType != kNoProbe) {
                repsDone += blockStatus.numRepsEachStim[index] - blockStatus.repsRemainingEachStim[1][index];
            }
        }
        blockStatus.repsDoneThisBlock = repsDone;
    }
}

@end
