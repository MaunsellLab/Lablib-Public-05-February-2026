//
// IDMIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMIdleState.h"

@implementation IDMIdleState

- (void)stateAction;
{
    [IDMTask.dataController disableData];
    [IDMTask.dataController disableDevices];
    [IDMTask.dataController stopDevices];
}

- (NSString *)name;
{
    return @"IDMIdle";
}

- (LLState *)nextState {

    if (IDMTask.mode == kTaskEnding) {
        return [IDMTask.stateSystem stateNamed:@"IDMStop"];
    }
    if (!(IDMTask.mode == kTaskIdle)) {
        return [IDMTask.stateSystem stateNamed:@"IDMIntertrial"];
    }
    else {
        return nil;
    }
}

@end
