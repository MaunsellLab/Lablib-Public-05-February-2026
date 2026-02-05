//
// OTStartStimulusState.m
// OptoTrain
// Copyright 2016-2026. All rights reserved.
//

#import "OTStartStimulusState.h"
#import "OTUtilities.h"

#define kAlpha          0.2
#define kBeta           2.0
#define kDelayWeighting 0.25
#define kMinLatencyMS   100
#define kMaxLatencyMS   500
#define kProbeOffsetMS  25

@implementation OTStartStimulusState

- (void)stateAction;
{
    float prob100, latencyMS, slowFactor, normalizedValue;

    [OTTask.dataDoc putEvent:@"gabor" withData:(Ptr)[[OTTask.stimuli gabor] gaborData]];
    [OTTask.stimuli startStimulus:OTTask.pT];

    // Here we instruct the synthetic response, using appropriate psychophysics.
    normalizedValue = fabs(OTTask.pT->contrastPC / 100.0);
    prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(normalizedValue / kAlpha) * kBeta)));
    if ((rand() % 100) < prob100) {
        slowFactor = exp(-OTTask.pT->contrastPC / kAlpha);         // faster response for higher stimValues (range 0-1)
        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) / (1 + kDelayWeighting) * slowFactor;
        OTTask.synthDataDevice.leverLatencyMS = OTTask.synthDataDevice.lickLatencyMS = latencyMS;
        [OTTask.synthDataDevice doLeverUp];
        [OTTask.synthDataDevice doLick];
    }
}

- (NSString *)name;
{
    return @"OTStartStimulus";
}

- (LLState *)nextState;
{
    if (OTTask.mode == kTaskIdle) {                             // switched to idle
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    if (OTTask.behaveMonitor.targetOnDayTimeS > 0) {            // stimulus on?
        return [OTTask.stateSystem stateNamed:@"OTWaitResponse"];
    }
    if (OTTask.behaveMonitor.state == kBehaveStateDone && !OTTask.behaveMonitor.doFreeRun) {
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    return nil;
}

@end
