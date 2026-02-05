//
// OMIdleState.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "OMIdleState.h"

@implementation OMIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"OMIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"OMStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"OMIntertrial"];
    }
    else {
        return nil;
    }
}

@end
