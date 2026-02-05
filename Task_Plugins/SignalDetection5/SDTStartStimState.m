//
// SDTStartStimState.m
// SignalDetection5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTStartStimState.h"

@implementation SDTStartStimState

- (void)stateAction;
{
    [task.stimuli startStimSequence];
}

- (NSString *)name;
{
    return @"SDTStartStim";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed || task.behaveMonitor.monitoredBehavior != kEye) {
            return [task.stateSystem stateNamed:@"SDTEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"SDTSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
