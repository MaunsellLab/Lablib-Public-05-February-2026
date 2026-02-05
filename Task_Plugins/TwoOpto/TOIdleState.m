//
// TOIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TOIdleState.h"

@implementation TOIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"TOIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"TOStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"TOIntertrial"];
    }
    else {
        return nil;
    }
}

@end
