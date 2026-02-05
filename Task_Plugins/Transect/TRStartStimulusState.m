//
// TRStartStimulusState.m
// Transect
// Copyright 2016-2026. All rights reserved.
//

#import "TRStartStimulusState.h"
#import "TRUtilities.h"

#define kAlpha          0.2
#define kBeta           2.0
#define kDelayWeighting 0.25
#define kMinLatencyMS   100
#define kMaxLatencyMS   500
#define kProbeOffsetMS  25

@implementation TRStartStimulusState

- (void)stateAction;
{
    float prob100, latencyMS, slowFactor, normalizedValue;

    [task.dataDoc putEvent:@"gabor" withData:(Ptr)[[task.stimuli gabor] gaborData]];

    [task.stimuli startStimulus:&trial];
    waitingForQuench = YES;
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
    return @"TRStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if (task.behaveMonitor.targetOnDayTimeS > 0) {        // stimulus on?
        return [task.stateSystem stateNamed:@"TRWaitResponse"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone && !task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    return nil;
}

- (void)quenchDone:(NSTimer *)timer;
{
    waitingForQuench = NO;
}

@end
