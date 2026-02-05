//
// PRFStimulateState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFStimulateState.h"

#define kL1     1.0
#define kL2     0.25
#define kSigma  0.25

@implementation PRFStimulateState

- (void)stateAction;
{
    float firingRateHz;
    
    [task playSoundNamed:@"fixate"];
    [task.stimuli startStimulus:trial];
    firingRateHz = kMaxSynthRate * (kL1 * trial.contrast0Value + kL2 * trial.contrast1Value) /
                                    (trial.contrast0Value + trial.contrast1Value + kSigma) + kSpontSynthRate;
    [task.synthDataDevice setSpikeRateHz:firingRateHz atTime:[LLSystemUtil getTimeS]];
}

- (NSString *)name;
{
    return @"PRFStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if (![task.stimuli stimulusOn]) {
        return [task.stateSystem stateNamed:@"PRFPoststim"];
    }
    return nil;
}

@end
