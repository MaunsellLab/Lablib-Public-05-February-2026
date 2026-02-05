//
// GRFUtilities.m
// GaborRFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "GRFUtilities.h"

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

@implementation GRFUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting bSetting;
    
    bSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    bSetting.acquireMS = task.behaveMonitor.acquireMS;
    bSetting.fixGraceMS = task.behaveMonitor.settleMS;
    bSetting.fixateMS = [task.defaults integerForKey:kGRFFixateMSKey];
    bSetting.fixateJitterPC = [task.defaults integerForKey:kGRFFixJitterPCKey];
    bSetting.responseTimeMS = task.behaveMonitor.reactMS;
    bSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    bSetting.minSaccadeDurMS = [task.defaults integerForKey:kGRFSaccadeTimeMSKey];
    bSetting.breakPunishMS = [task.defaults integerForKey:kGRFErrorTimeoutMSKey];
    bSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    bSetting.fixWinWidthDeg = [task.defaults floatForKey:kGRFFixWindowWidthDegKey];
    bSetting.respWinWidthDeg = [task.defaults floatForKey:kGRFRespWindowWidthDegKey];
    return &bSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.stimDurationMS =  [task.defaults integerForKey:kGRFStimDurationMSKey];
    stimSetting.stimDurJitterPC =  [task.defaults integerForKey:kGRFStimJitterPCKey];
    stimSetting.interStimMS =  [task.defaults integerForKey:kGRFInterstimMSKey];
    stimSetting.interStimJitterPC = [task.defaults integerForKey:kGRFInterstimJitterPCKey];
    stimSetting.stimDistribution =  [task.defaults integerForKey:kGRFStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [task.defaults integerForKey:kGRFPreStimMinMSKey];
    stimSetting.meanTargetOnTimeMS = [task.defaults integerForKey:kGRFMeanTargetMSKey];
    stimSetting.maxTargetOnTimeMS = [task.defaults integerForKey:kGRFPreStimMaxMSKey];
    stimSetting.changeScale =  [task.defaults integerForKey:kGRFChangeScaleKey];
    stimSetting.orientationChanges =  [task.defaults integerForKey:kGRFOrientationChangesKey];
    stimSetting.maxChangeDeg =  [task.defaults floatForKey:kGRFMaxDirChangeDegKey];
    stimSetting.minChangeDeg =  [task.defaults floatForKey:kGRFMinDirChangeDegKey];
    stimSetting.changeRemains =  [task.defaults boolForKey:kGRFChangeRemainKey];
    return &stimSetting;
}

+ (void)postFileEvents;
{
    long lValue;
    MapSettings settings;
    char *idString = "GaborRFMap Version 3.1";
    
    [GRFUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[GRFUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[GRFUtilities getStimSetting]];
    [task.mapStimTable0 updateBlockParameters];
    settings = [task.mapStimTable0 mapSettings];
    [task.dataDoc putEvent:@"map0Settings" withData:&settings];
    [task.mapStimTable1 updateBlockParameters];
    settings = [task.mapStimTable1 mapSettings];
    [task.dataDoc putEvent:@"map1Settings" withData:&settings];

    lValue = [task.defaults integerForKey:kGRFStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGRFInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGRFMapStimDurationMSKey];
    [task.dataDoc putEvent:@"mapStimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGRFMapInterstimDurationMSKey];
    [task.dataDoc putEvent:@"mapInterstimDurationMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kGRFPreStimMaxMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGRFPreStimMinMSKey];
    [task.dataDoc putEvent:@"minTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGRFSpike0StimKey];
    [task.dataDoc putEvent:@"spike0Stim" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kGRFSpike1StimKey];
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
        [GRFUtilities reset];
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

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    blockStatus.changes = [task.defaults integerForKey:kGRFOrientationChangesKey];
    blockStatus.instructTrials = [task.defaults integerForKey:kGRFInstructionTrialsKey];
    NSArray *changeArray = [task.defaults arrayForKey:kGRFChangeArrayKey];
    for (long index = 0; index < blockStatus.changes; index++) {
        NSDictionary *entryDict = changeArray[index];
        blockStatus.orientationChangeDeg[index] = [[entryDict valueForKey:kGRFChangeKey] floatValue];
        blockStatus.validReps[index] = [[entryDict valueForKey:kGRFValidRepsKey] longValue];
        blockStatus.invalidReps[index] = [[entryDict valueForKey:kGRFInvalidRepsKey] longValue];
    }
    [task.mapStimTable0 updateBlockParameters];
    [task.mapStimTable1 updateBlockParameters];
    mappingBlockStatus.blockLimit = [task.defaults integerForKey:kGRFMappingBlocksKey];
    mappingBlockStatus.stimLimit = task.mapStimTable0.stimInBlock;
}

+ (void)updateCatchTrialPC;
{
    long stimulusMS = [task.defaults integerForKey:kGRFStimDurationMSKey];
    long interstimMS = [task.defaults integerForKey:kGRFInterstimMSKey];
    float meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    float minTargetS = [task.defaults integerForKey:kGRFPreStimMinMSKey] / 1000.0;
    float meanTargetS = [task.defaults integerForKey:kGRFMeanTargetMSKey] / 1000.0;
    float lambda = log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz);
    float maxTargetS = [task.defaults integerForKey:kGRFPreStimMaxMSKey] / 1000.0 -
                        minTargetS + 1.0 / meanRateHz;
    float catchTrialMaxPC = exp(-lambda * maxTargetS) *100.0;
    
    [task.defaults setFloat:catchTrialMaxPC forKey:kGRFCatchTrialMaxPCKey];
    if ([task.defaults floatForKey:kGRFCatchTrialPCKey] > catchTrialMaxPC) {
        [task.defaults setFloat:catchTrialMaxPC forKey:kGRFCatchTrialPCKey];
    }
}

@end
