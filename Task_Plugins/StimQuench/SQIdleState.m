//
// SQIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "SQIdleState.h"

@implementation SQIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"SQIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"SQStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"SQIntertrial"];
    }
    else {
        return nil;
    }
}

@end
