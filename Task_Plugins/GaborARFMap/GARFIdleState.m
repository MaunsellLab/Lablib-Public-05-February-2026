//
// GARFIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFIdleState.h"

@implementation GARFIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    blockStatus.instructDone = 0;                    // do new instructions trials on restart
}

- (NSString *)name {

    return @"GARFIdle";
}

- (LLState *)nextState {

    if (task.mode == kTaskEnding) {
        return [task.stateSystem stateNamed:@"GARFStop"];
    }
    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"GARFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
