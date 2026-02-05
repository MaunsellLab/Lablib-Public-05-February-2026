//
// ASTStartStimState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTStartStimState.h"

@implementation ASTStartStimState

- (void)stateAction;
{
    [task.stimuli startStimSequence];
}

- (NSString *)name;
{
    return @"ASTStartStim";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed || task.behaveMonitor.monitoredBehavior != kEye) {
            return [task.stateSystem stateNamed:@"ASTEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"ASTSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
