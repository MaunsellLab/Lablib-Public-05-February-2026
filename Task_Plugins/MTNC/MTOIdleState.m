//
// MTOIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOIdleState.h"

@implementation MTOIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    task.pBS->instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name;
{
    return @"MTOIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MTOStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"MTOIntertrial"];
    }
    else {
        return nil;
    }
}

@end
