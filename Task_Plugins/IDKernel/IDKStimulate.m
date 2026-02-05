//
// IDKStimulate.m
// IDKernel
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKStimulate.h" 
#import "IDKUtilities.h"

@implementation IDKStimulate

- (void)stateAction;
{
    [IDKTask.behaveMonitor markPrestimStart];
    [IDKTask.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"IDKStimulate";
}

- (LLState *)nextState;
{
    if (IDKTask.mode == kTaskIdle) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    if (IDKTask.behaveMonitor.state == kBehaveStateDone) {
        if (IDKTask.behaveMonitor.eotCode == kEOTFailed || IDKTask.behaveMonitor.monitoredBehavior != kEye) {
            return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
        }
        else {
            return [IDKTask.stateSystem stateNamed:@"IDKSaccade"];
        }
    }
    return nil;
}

@end
