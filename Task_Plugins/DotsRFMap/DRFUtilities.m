//
// DRFUtilities.m
// DotsRFMap
//
// Copyright 2013-2026 All rights reserved.
//
//

#import "DRFUtilities.h"

#define kCohStepKey         @"stepCoh"
#define kCohRepsKey         @"stepReps"
#define kC50Squared         0.09
#define kDrivenRate         100.0
#define kSpontRate          5.0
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

NSLock *updateLock = nil;

@implementation DRFUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.breakPunishMS = [task.defaults integerForKey:kDRFErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [task.defaults floatForKey:kDRFFixWindowWidthDegKey];
    behaviorSetting.fixateMS = ([task.defaults integerForKey:kDRFMapStimDurationMSKey] +
                                [task.defaults integerForKey:kDRFMapInterstimDurMSKey]) *
                                [task.defaults integerForKey:kDRFMapStimPerTrialKey];
    return &behaviorSetting;
}

+ (void)postFileEvents;
{
    long lValue;
    MapSettings settings;
    char *idString = "DotsRFMap Version 1.0";
    
    [DRFUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"blockStatus" withData:task.pBS];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[DRFUtilities getBehaviorSetting]];
    [task.mapStimTable updateBlockStatus];
    MappingBlockStatus status = task.mapStimTable.blockStatus;
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:&status];
    settings = [task.mapStimTable mapSettings];
    [task.dataDoc putEvent:@"mapSettings" withData:&settings];

    lValue = [task.defaults integerForKey:kDRFStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kDRFInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kDRFMapStimDurationMSKey];
    [task.dataDoc putEvent:@"mapStimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kDRFMapInterstimDurMSKey];
    [task.dataDoc putEvent:@"mapInterstimDurationMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kDRFSpikeChannelKey];
    [task.dataDoc putEvent:@"spikeChannel" withData:(void *)&lValue];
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
        [DRFUtilities reset];
    }
    else {
        task.resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronoous call from endTrial to ensure it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    [DRFUtilities updateBlockStatus];
    task.pBS->blocksDone = 0;
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)task.pBS];
    [task.mapStimTable reset];
    MappingBlockStatus status = task.mapStimTable.blockStatus;
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:&status];
    long lValue = 0;
    [task.dataDoc putEvent:@"reset" withData:&lValue];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

// Get the parameters from user defaults that control which coherences are displayed in a block; use them to load
// the blockStatus structure. If critical values have changed, force a reset. The following are critical:
// base coherences, numbers of steps, values of steps.
+ (void)updateBlockStatus;
{
    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }
    task.pBS->blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kDRFBlockLimitKey];
    [task.mapStimTable updateBlockStatus];
    [updateLock unlock];
}

@end
