//
// GRFStimulate.m
// GaborRFMap
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFStimulate.h" 
#import "GRFUtilities.h"

@implementation GRFStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimSequence];
}

- (NSString *)name {

    return @"GRFStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"GRFEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"GRFSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
