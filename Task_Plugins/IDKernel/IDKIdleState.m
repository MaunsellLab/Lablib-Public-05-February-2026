//
// IDKIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKIdleState.h"

@implementation IDKIdleState

- (void)stateAction;
{
    [IDKTask.dataController disableData];
    [IDKTask.dataController disableDevices];
    [IDKTask.dataController stopDevices];
}

- (NSString *)name;
{
    return @"IDKIdle";
}

- (LLState *)nextState {

    if (IDKTask.mode == kTaskEnding) {
        return [IDKTask.stateSystem stateNamed:@"IDKStop"];
    }
    if (!(IDKTask.mode == kTaskIdle)) {
        return [IDKTask.stateSystem stateNamed:@"IDKIntertrial"];
    }
    else {
        return nil;
    }
}

@end
