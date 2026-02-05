//
// ASTIdleState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTIdleState.h"

@implementation ASTIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.digitalOut outputEventName:@"idle" withData:0];
}

- (NSString *)name {

    return @"ASTIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"ASTStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"ASTIntertrial"];
    }
    else {
        return nil;
    }
}

@end
