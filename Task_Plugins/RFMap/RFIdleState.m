//
// RFIdleState.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFIdleState.h"

@implementation RFIdleState

- (void)stateAction {

    stimuli.behaviorMode = kBehaviorAlways;
    [task.dataController disableData];
    [task.dataController disableDevices];
}

- (NSString *)name {

    return @"RFIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"stop"];
    }
    if (task.mode == kTaskRunning) {
        return [task.stateSystem stateNamed:@"RFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
