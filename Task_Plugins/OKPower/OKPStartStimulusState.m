//
// OKPStartStimulusState.m
// OKPower
// Copyright 2016-2026. All rights reserved.
//

#import "OKPStartStimulusState.h"
#import "OKPUtilities.h"

@implementation OKPStartStimulusState

// Note that the "stimulus" for OKP is the optogenetic stimulus plus the (typically delayed) visual stimulus.
// The entire sequence is triggered here, with the photodiode going immediately to start the AO,
// and the Gabors coming up later.  Technically this is a pre-stimulus period start from the perspective of
// the LLBehaveMonitor.  It has been given a photodiode to target delay value to let it compensate for the
// prestim time.

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimulus:&trial];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.tooFastMS];
    [task.dataDoc putEvent:@"trialLeverDown"];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"OKPStartStimulus";
}

// We wait here until we get word that the visual stimulus has been presented.  Then we go to the too fast
// state.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    if (task.behaveMonitor.targetOnDayTimeS > 0) {                // stimulus on?
        return [task.stateSystem stateNamed:@"OKPWaitResponse"];
    }
    return nil;
}

@end
