//
//  MTNStimulate.m
//  MTNAN
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTNStimulate.h" 
#import "MTNUtilities.h"

@implementation MTNStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"MTNStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];            // finished presenting catch trail
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"MTNEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"MTNSaccade"];         // saccade during the response period
        }
    }
    return nil;
}

@end
