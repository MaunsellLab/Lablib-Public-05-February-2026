//
// OKPIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKPIdleState.h"

@implementation OKPIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [task.stimuli backgroundDim];
}

- (NSString *)name {

    return @"OKPIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"OKPStop"];
    }
    if (task.mode != kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKPIntertrial"];
    }
    else {
        return nil;
    }
}

@end
