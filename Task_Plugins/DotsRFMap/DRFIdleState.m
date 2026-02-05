//
// DRFIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFIdleState.h"

@implementation DRFIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
}

- (NSString *)name {

    return @"DRFIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"DRFStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"DRFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
