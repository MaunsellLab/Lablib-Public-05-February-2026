//
// MTSIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSIdleState.h"

@implementation MTSIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    task.pBS->instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name;
{
    return @"MTSIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MTSStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"MTSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
