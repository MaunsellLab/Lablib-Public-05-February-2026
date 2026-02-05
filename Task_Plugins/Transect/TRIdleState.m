//
// TRIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TRIdleState.h"

@implementation TRIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"TRIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"TRStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"TRIntertrial"];
    }
    else {
        return nil;
    }
}

@end
