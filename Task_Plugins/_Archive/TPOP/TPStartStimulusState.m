//
//  TPStartStimulusState.m
//  TPOP
//  Copyright 2016. All rights reserved.
//

#import "TPStartStimulusState.h"
#import "TPUtilities.h"

#define kAlpha          ((trial.probeTrial) ? 0.1 : 0.2)
#define kBeta           2.0
#define kDelayWeighting 0.25
#define kMinLatencyMS   100
#define kMaxLatencyMS   500
#define kProbeOffsetMS  25

@implementation TPStartStimulusState

- (void)stateAction;
{
    float prob100, latencyMS, slowFactor, normalizedValue;

    if (trial.primaryStimType == kVisual) {
        [task.dataDoc putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];
        [stimuli startStimulus:&trial];
    }
    if (trial.primaryStimType == kOnePhoton || trial.probeStimType != kNoProbe) {
        if (task.dataController.usingSyntheticDevice) {
            [task.nidaq start:nidaqTask];
        }
        [task.dataController digitalOutputBitsOn:kLaserBit];  // trigger laser
        [task.dataController digitalOutputBitsOff:kLaserBit]; // restore laser trigger line
        stimulusOnTimeS = [LLSystemUtil getTimeS];
    }

    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kTPTooFastMSKey]];

    // Here we instruct the synthetic response, using appropriate psychophysics.

    normalizedValue = fabs(trial.primaryStimValue / ((trial.primaryStimType == kVisual) ? 100.0 : 1.0));
    prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(normalizedValue / kAlpha) * kBeta)));
    if ((rand() % 100) < prob100) {
        slowFactor = exp(-trial.primaryStimValue / kAlpha);         // faster response for higher stimValues (range 0-1)
        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) / (1 + kDelayWeighting) * slowFactor;
        if (trial.probeTrial) {
            latencyMS -= kProbeOffsetMS;
        }
        task.synthDataDevice.leverLatencyMS = latencyMS;
        [task.synthDataDevice doLeverUp];
    }
}

- (NSString *)name;
{
    return @"TPStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    if (!task.leverDown || (keyCode != -1)) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"TPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TPWaitResponse"];
    }
    return nil;
}

@end
