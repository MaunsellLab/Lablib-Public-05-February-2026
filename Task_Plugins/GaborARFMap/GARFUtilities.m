//
// GARFUtilities.m
// GaborARFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "GARFUtilities.h"

#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0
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

@implementation GARFUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting bSetting;
    
    bSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    bSetting.acquireMS = task.behaveMonitor.acquireMS;
    bSetting.fixGraceMS = task.behaveMonitor.settleMS;
    bSetting.fixateMS = [task.defaults integerForKey:kGARFFixateMSKey];
    bSetting.fixateJitterPC = [task.defaults integerForKey:kGARFFixJitterPCKey];
    bSetting.responseTimeMS = task.behaveMonitor.reactMS;
    bSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    bSetting.minSaccadeDurMS = [task.defaults integerForKey:kGARFSaccadeTimeMSKey];
    bSetting.breakPunishMS = [task.defaults integerForKey:kGARFErrorTimeoutMSKey];
    bSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    bSetting.fixWinWidthDeg = [task.defaults floatForKey:kGARFFixWindowWidthDegKey];
    bSetting.respWinWidthDeg = [task.defaults floatForKey:kGARFRespWindowWidthDegKey];
    return &bSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.stimDurationMS =  [task.defaults integerForKey:kGARFStimDurationMSKey];
    stimSetting.stimDurJitterPC =  [task.defaults integerForKey:kGARFStimJitterPCKey];
    stimSetting.interStimMS =  [task.defaults integerForKey:kGARFInterstimMSKey];
    stimSetting.interStimJitterPC = [task.defaults integerForKey:kGARFInterstimJitterPCKey];
    stimSetting.stimDistribution =  [task.defaults integerForKey:kGARFStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [task.defaults integerForKey:kGARFPreStimMinMSKey];
    stimSetting.meanTargetOnTimeMS = [task.defaults integerForKey:kGARFMeanTargetMSKey];
    stimSetting.maxTargetOnTimeMS = [task.defaults integerForKey:kGARFPreStimMaxMSKey];
    stimSetting.changeScale =  [task.defaults integerForKey:kGARFChangeScaleKey];
    stimSetting.orientationChanges =  [task.defaults integerForKey:kGARFOrientationChangesKey];
    stimSetting.maxChangeDeg =  [task.defaults floatForKey:kGARFMaxDirChangeDegKey];
    stimSetting.minChangeDeg =  [task.defaults floatForKey:kGARFMinDirChangeDegKey];
    stimSetting.changeRemains =  [task.defaults boolForKey:kGARFChangeRemainKey];
    return &stimSetting;
}

+ (void)postFileEvents;
{
    long lValue;
    MapSettings settings;
    char *idString = "GaborARFMap Version 3.1";
    
    [GARFUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[GARFUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[GARFUtilities getStimSetting]];
    [task.mapStimTable0 updateBlockParameters];
    settings = [task.mapStimTable0 mapSettings];
    [task.dataDoc putEvent:@"map0Settings" withData:&settings];
    [task.mapStimTable1 updateBlockParameters];
    settings = [task.mapStimTable1 mapSettings];
    [task.dataDoc putEvent:@"map1Settings" withData:&settings];

    lValue = [task.defaults integerForKey:kGARFStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGARFInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGARFMapStimDurationMSKey];
    [task.dataDoc putEvent:@"mapStimDurationMS" withData:&lValue];
//    lValue = [task.defaults integerForKey:kGARFMapToneDelayMSKey];
//    [task.dataDoc putEvent:@"mapToneDelayMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGARFMapInterstimDurationMSKey];
    [task.dataDoc putEvent:@"mapInterstimDurationMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGARFPreStimMaxMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGARFPreStimMinMSKey];
    [task.dataDoc putEvent:@"minTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGARFSpike0StimKey];
    [task.dataDoc putEvent:@"spike0Stim" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGARFSpike1StimKey];
    [task.dataDoc putEvent:@"spike1Stim" withData:(void *)&lValue];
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

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [GARFUtilities reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    [task.dataDoc putEvent:@"reset" withData:&resetType];
    [task.digitalOut outputEventName:@"reset" withData:resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    blockStatus.changes = [task.defaults integerForKey:kGARFOrientationChangesKey];
    blockStatus.instructTrials = [task.defaults integerForKey:kGARFInstructionTrialsKey];
    NSArray *changeArray = [task.defaults arrayForKey:kGARFChangeArrayKey];
    for (long index = 0; index < blockStatus.changes; index++) {
        NSDictionary *entryDict = changeArray[index];
        blockStatus.orientationChangeDeg[index] = [[entryDict valueForKey:kGARFChangeKey] floatValue];
        blockStatus.validReps[index] = [[entryDict valueForKey:kGARFValidRepsKey] longValue];
        blockStatus.invalidReps[index] = [[entryDict valueForKey:kGARFInvalidRepsKey] longValue];
    }
    [task.mapStimTable0 updateBlockParameters];
    [task.mapStimTable1 updateBlockParameters];
    mappingBlockStatus.blockLimit = [task.defaults integerForKey:kGARFMappingBlocksKey];
    mappingBlockStatus.stimLimit = task.mapStimTable0.stimInBlock;
}

+ (void)updateCatchTrialPC;
{
    long stimulusMS = [task.defaults integerForKey:kGARFStimDurationMSKey];
    long interstimMS = [task.defaults integerForKey:kGARFInterstimMSKey];
    float meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    float minTargetS = [task.defaults integerForKey:kGARFPreStimMinMSKey] / 1000.0;
    float meanTargetS = [task.defaults integerForKey:kGARFMeanTargetMSKey] / 1000.0;
    float lambda = log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz);
    float maxTargetS = [task.defaults integerForKey:kGARFPreStimMaxMSKey] / 1000.0 -
                        minTargetS + 1.0 / meanRateHz;
    float catchTrialMaxPC = exp(-lambda * maxTargetS) *100.0;
    
    [task.defaults setFloat:catchTrialMaxPC forKey:kGARFCatchTrialMaxPCKey];
    if ([task.defaults floatForKey:kGARFCatchTrialPCKey] > catchTrialMaxPC) {
        [task.defaults setFloat:catchTrialMaxPC forKey:kGARFCatchTrialPCKey];
    }
}

@end
