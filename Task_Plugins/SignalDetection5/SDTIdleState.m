//
// SDTIdleState.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTIdleState.h"

@implementation SDTIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.digitalOut outputEventName:@"idle" withData:0];
}

- (NSString *)name {

    return @"SDTIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"SDTStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"SDTIntertrial"];
    }
    else {
        return nil;
    }
}

@end
