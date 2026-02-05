//
// OKIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKIdleState.h"

@implementation OKIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [task.stimuli backgroundDim];
}

- (NSString *)name {

    return @"OKIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"OKStop"];
    }
    if (task.mode != kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKIntertrial"];
    }
    else {
        return nil;
    }
}

@end
