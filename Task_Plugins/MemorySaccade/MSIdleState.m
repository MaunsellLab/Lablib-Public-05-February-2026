//
// MSIdleState.m
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSIdleState.h"

@implementation MSIdleState

- (void)stateAction;
{
    [msTask.dataController disableData];
    [msTask.dataController disableDevices];
    [msTask.dataController stopDevices];
    [msTask.digitalOut outputEventName:@"idle" withData:0x0000];
}

- (NSString *)name {

    return @"MSIdle";
}

- (LLState *)nextState {

    if (msTask.mode == kTaskEnding) {
        return [msTask.stateSystem stateNamed:@"MSStop"];
    }
    if (!(msTask.mode == kTaskIdle)) {
        return [msTask.stateSystem stateNamed:@"MSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
