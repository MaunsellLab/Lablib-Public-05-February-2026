//
// POStartStimulusState.m
// Pavlop
// Copyright 2016-2025. All rights reserved.
//

#import "POStartStimulusState.h"
#import "POUtilities.h"

@implementation POStartStimulusState

- (void)stateAction;
{
    float prob100, latencyMS, slowFactor, normalizedValue;

    [task.dataDoc putEvent:@"gabor" withData:(Ptr)[[task.stimuli gabor] gaborData]];
    [task.stimuli startStimulus:&trial];
    task.waitingForQuench = YES;
    dispatch_async(dispatch_get_main_queue(), ^{
        [NSTimer scheduledTimerWithTimeInterval:(trial.quenchDurMS + trial.quenchDelayMS) / 1000.0
                                target:self selector:@selector(quenchDone:) userInfo:nil repeats:NO];
    });

    // Here we instruct the synthetic response, using appropriate psychophysics.
    normalizedValue = fabs(trial.contrastPC / 100.0);
    prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(normalizedValue / kAlpha) * kBeta)));
    if ((rand() % 100) < prob100) {
        slowFactor = exp(-trial.contrastPC / kAlpha);         // faster response for higher stimValues (range 0-1)
        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) / (1 + kDelayWeighting) * slowFactor;
        task.synthDataDevice.leverLatencyMS = task.synthDataDevice.lickLatencyMS = latencyMS;
        [task.synthDataDevice doLeverUp];
        [task.synthDataDevice doLick];
    }
}

- (NSString *)name;
{
    return @"POStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"POEndtrial"];
    }
    if (task.behaveMonitor.targetOnDayTimeS > 0) {          // stimulus on?
        return [task.stateSystem stateNamed:@"PORewardDelay"];
    }
    return nil;
}

- (void)quenchDone:(NSTimer *)timer;
{
    task.waitingForQuench = NO;
}

@end
