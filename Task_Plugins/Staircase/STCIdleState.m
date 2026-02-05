//
// STCIdleState.m
//
// Copyright 2018-2026 All rights reserved.
//

#import "STCIdleState.h"

@implementation STCIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"STCIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"STCStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"STCIntertrial"];
    }
    else {
        return nil;
    }
}

@end
