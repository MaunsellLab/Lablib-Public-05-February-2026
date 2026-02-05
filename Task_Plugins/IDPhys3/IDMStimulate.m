//
// IDMStimulate.m
// IDPhys3
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMStimulate.h" 
#import "IDMUtilities.h"

@implementation IDMStimulate

- (void)stateAction;
{
    [IDMTask.behaveMonitor markPrestimStart];
    [IDMTask.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"IDMStimulate";
}

- (LLState *)nextState;
{
    if (IDMTask.mode == kTaskIdle) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    if (IDMTask.behaveMonitor.state == kBehaveStateDone) {
        if (IDMTask.behaveMonitor.eotCode == kEOTFailed || IDMTask.behaveMonitor.monitoredBehavior != kEye) {
            return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
        }
        else {
            return [IDMTask.stateSystem stateNamed:@"IDMSaccade"];
        }
    }
    return nil;
}

@end
