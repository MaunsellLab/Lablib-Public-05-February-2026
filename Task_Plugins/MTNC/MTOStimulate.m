//
// MTOStimulate.m
// MTNC
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOStimulate.h" 
#import "MTOUtilities.h"

@implementation MTOStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"MTOStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"MTOEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"MTOSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
