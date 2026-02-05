//
// MTDIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDIdleState.h"

@implementation MTDIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    task.pBS->instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name;
{
    return @"MTDIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"MTDStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"MTDIntertrial"];
    }
    else {
        return nil;
    }
}

@end
