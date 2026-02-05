//
// IDPIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPIdleState.h"

@implementation IDPIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name;
{
    return @"IDPIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"IDPStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"IDPIntertrial"];
    }
    else {
        return nil;
    }
}

@end
