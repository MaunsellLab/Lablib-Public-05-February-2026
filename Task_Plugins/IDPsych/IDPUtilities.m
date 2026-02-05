//
// IDPUtilities.m
// IDPsych
//
// Copyright 2013-2026 All rights reserved.
//

#import "IDPUtilities.h"
#import <Lablib/LLMathUtil.h>

#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0

@implementation IDPUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [task.defaults integerForKey:kIDPFixateMSKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [task.defaults integerForKey:kIDPSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [task.defaults integerForKey:kIDPErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [task.defaults floatForKey:kIDPFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [task.defaults floatForKey:kIDPRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (void)postFileEvents;
{
    char *idString = "IDPsych Version 1.0";
    
    [IDPUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[IDPUtilities getBehaviorSetting]];
    long lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDPReactMSKey];
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    float fValue = task.stimController.frameRateHz;
    [task.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDPJointStairsKey];
    [task.dataDoc putEvent:@"stairType" withData:&lValue];
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [IDPUtilities reset];
    }
    else {
        task.resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronoous call from endTrial to ensure it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    float baseCohPC = [task.defaults integerForKey:kIDPBaseCohPCKey];
    float maxStepCohPC = [task.defaults integerForKey:kIDPMaxCohStepPCKey];
    float minStepCohPC = [task.defaults integerForKey:kIDPMinCohStepPCKey];
    long revBeforeChangeStep = [task.defaults integerForKey:kIDPRevBeforeChangeStepKey];
    float fixedStartCohStepPC = [task.defaults floatForKey:kIDPFixedStartCohStepPCKey];

    for (LLStaircase *staircase in task.staircases.allValues) {
        staircase.baseValue = baseCohPC;
        staircase.limitValue = ([staircase.name containsString:@"Dec"]) ? 0 : 100;
        staircase.maxStep = maxStepCohPC;
        staircase.minStep = minStepCohPC;
        staircase.revBeforeStepChange = revBeforeChangeStep;
        staircase.fixedStartStep = fixedStartCohStepPC;
        [staircase reset];
    }
    long resetType = 0;
    [task.dataDoc putEvent:@"reset" withData:&resetType];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrLDecCohStepPCKey];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrRDecCohStepPCKey];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrLRDecCohStepPCKey];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrLIncCohStepPCKey];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrRIncCohStepPCKey];
    [task.defaults setFloat:maxStepCohPC forKey:kIDPCurrLRIncCohStepPCKey];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

@end
