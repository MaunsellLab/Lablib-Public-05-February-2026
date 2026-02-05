//
// POEndtrialState.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "POEndtrialState.h"
#import "POUtilities.h"

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface POEndtrialState()
@property (assign) LLReward   reward;
@end

@implementation POEndtrialState

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify;
    float totalRunTimeS, minRunTimeS, minTrialTimeS;

    [task.stimuli stopAllStimuli];
    [task.dataController stopScanOfType:kAnalogOutputType];
    [task.dataController setAOPowerToMinimum];
    [task.dataController shutter:kShutterClosed];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    EOTType eotCode = (task.mode == kTaskIdle) ? kEOTQuit : kEOTCorrect;
    if (eotCode == kEOTCorrect) {
        if (trialCertify == 0L) {                                           // count trial
            blockStatus.repsRemainingEachStim[trial.stimulusIndex]--;
        }
        float slowFactor = exp(-trial.contrastPC / kAlpha);             // faster for hi contrast (range 0-1)
        float latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) / (1 + kDelayWeighting) * slowFactor;
        task.synthDataDevice.leverLatencyMS = task.synthDataDevice.lickLatencyMS = latencyMS;
        [task.synthDataDevice doLeverUp];
        [task.synthDataDevice doLick];
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([task.defaults integerForKey:kPOIntertrialMS] +
                                                          trial.preStimMS + kRTAllowanceMS) / 1000.0);
    minRunTimeS = [task.defaults floatForKey:kPOMinRunTimeS] + minTrialTimeS;
    totalRunTimeS = [task.defaults floatForKey:kPOTotalRunTimeS] + endTimeS - task.trialStartTimeS;
    [task.defaults setFloat:minRunTimeS forKey:kPOMinRunTimeS];
    [task.defaults setFloat:totalRunTimeS forKey:kPOTotalRunTimeS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    [task.synthDataDevice doLeverUp];
    if (task.resetFlag) {
        [POUtilities reset];
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"POEndtrial";
}

- (LLState *)nextState;
{
    if (task.waitingForQuench || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"POIdle"];
    }
    return [task.stateSystem stateNamed:@"POIntertrial"];
}

@end
