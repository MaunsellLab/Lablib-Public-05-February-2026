//
// FTIdleState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTIdleState.h"

@implementation FTIdleState

- (void)stateAction {

    [task.dataController disableData];
    [task.dataController disableDevices];
}

- (NSString *)name {

    return @"Idle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"Stop"];
    }
    if (task.mode != kTaskIdle) {
        return [task.stateSystem stateNamed:@"Intertrial"];
    }
    else {
        return nil;
    }
}

@end
