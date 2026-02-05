//
// POIdleState.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "POIdleState.h"

@implementation POIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name;
{
    return @"POIdle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"POStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"POIntertrial"];
    }
    else {
        return nil;
    }
}

@end
