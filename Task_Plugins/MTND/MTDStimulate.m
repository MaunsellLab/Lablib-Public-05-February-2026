//
// MTDStimulate.m
// MTND
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDStimulate.h" 
#import "MTDUtilities.h"

@implementation MTDStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"MTDStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"MTDEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"MTDSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
