//
//  MTCStimulate.m
//  MTCAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCStimulate.h" 
#import "MTCUtilities.h"

@implementation MTCStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"MTCStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"MTCEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"MTCSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
