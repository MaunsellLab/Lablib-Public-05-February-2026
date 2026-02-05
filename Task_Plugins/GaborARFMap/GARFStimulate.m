//
// GARFStimulate.m
// GaborARFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFStimulate.h"
#import "GARFUtilities.h"

@implementation GARFStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimSequence];
}

- (NSString *)name {

    return @"GARFStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"GARFEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"GARFSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
