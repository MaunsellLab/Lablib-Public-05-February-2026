//
// IDRStimulate.m
// IDReadout
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRStimulate.h" 
#import "IDRUtilities.h"

@implementation IDRStimulate

- (void)stateAction;
{
    [IDRTask.behaveMonitor markPrestimStart];
    [IDRTask.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"IDRStimulate";
}

- (LLState *)nextState;
{
    if (IDRTask.mode == kTaskIdle) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    if (IDRTask.behaveMonitor.state == kBehaveStateDone) {
        if (IDRTask.behaveMonitor.eotCode == kEOTFailed || IDRTask.behaveMonitor.monitoredBehavior != kEye) {
            return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
        }
        else {
            return [IDRTask.stateSystem stateNamed:@"IDRSaccade"];
        }
    }
    return nil;
}

@end
