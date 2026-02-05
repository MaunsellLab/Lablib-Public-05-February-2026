//
// MTSStimulate.m
// MTSigma
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSStimulate.h" 
#import "MTSUtilities.h"

@implementation MTSStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"MTSStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"MTSEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"MTSSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
