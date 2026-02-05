//
// STCStartStimulusState.m
// Staircase
// Copyright 2016-2026. All rights reserved.
//

#import "STCStartStimulusState.h"
#import "STCUtilities.h"

#define kMinLatencyMS   100
#define kMaxLatencyMS   250

@implementation STCStartStimulusState

- (void)stateAction;
{
    float prob100, latencyMS, FARatePC, lapseRatePC, alpha;

    [task.stimuli startStimulus:&STCTrial];             // present the Gabor stimulus

    // Here we instruct the synthetic response, using appropriate psychophysics.

    FARatePC = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCFARatePCKey];
    lapseRatePC = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCLapseRatePCKey];
    alpha = (blockStatus.stimType == kGaborType) ?
                [[NSUserDefaults standardUserDefaults] floatForKey:kSTCSynthThresholdPCKey] :
                [[NSUserDefaults standardUserDefaults] floatForKey:kSTCSynthThresholdMWKey];
    prob100 = 100 - lapseRatePC - (100 - lapseRatePC - FARatePC) *
                        exp(-exp(log(STCTrial.stimulusValue / alpha) * kQuestBeta));
    if ((rand() % 100) < prob100) {
        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) * (100.0 - prob100) / 100;
        task.synthDataDevice.leverLatencyMS = task.synthDataDevice.lickLatencyMS  = latencyMS;
        [task.synthDataDevice doLeverUp];
        [task.synthDataDevice doLick];
    }
}

- (NSString *)name;
{
    return @"STCStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                                   // switched to idle
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    if ([task.behaveMonitor targetOnDayTimeS] > 0) {             // stimulus on?
        return [task.stateSystem stateNamed:@"STCWaitResponse"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    return nil;
}

@end
