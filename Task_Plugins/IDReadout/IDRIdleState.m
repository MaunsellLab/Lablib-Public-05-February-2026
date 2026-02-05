//
// IDRIdleState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRIdleState.h"

@implementation IDRIdleState

- (void)stateAction;
{
    [IDRTask.dataController disableData];
    [IDRTask.dataController disableDevices];
    [IDRTask.dataController stopDevices];
}

- (NSString *)name;
{
    return @"IDRIdle";
}

- (LLState *)nextState {

    if (IDRTask.mode == kTaskEnding) {
        return [IDRTask.stateSystem stateNamed:@"IDRStop"];
    }
    if (!(IDRTask.mode == kTaskIdle)) {
        return [IDRTask.stateSystem stateNamed:@"IDRIntertrial"];
    }
    else {
        return nil;
    }
}

@end
