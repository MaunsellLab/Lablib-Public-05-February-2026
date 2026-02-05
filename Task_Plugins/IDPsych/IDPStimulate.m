//
// IDPStimulate.m
// IDPsych
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPStimulate.h" 
#import "IDPUtilities.h"

@implementation IDPStimulate

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    [task.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"IDPStimulate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        if (task.behaveMonitor.eotCode == kEOTFailed) {
            return [task.stateSystem stateNamed:@"IDPEndtrial"];
        }
        else {
            return [task.stateSystem stateNamed:@"IDPSaccade"];
        }
    }
    return nil;
}

@end
