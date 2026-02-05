//
// OTIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OTIdleState.h"

@implementation OTIdleState

- (void)stateAction;
{
    [OTTask.dataController disableData];
    [OTTask.dataController disableDevices];
    [OTTask.dataController stopDevices];
}

- (NSString *)name {

    return @"OTIdle";
}

- (LLState *)nextState {

    if (OTTask.mode == kTaskEnding) {
        return [OTTask.stateSystem stateNamed:@"OTStop"];
    }
    if (!(OTTask.mode == kTaskIdle)) {
        return [OTTask.stateSystem stateNamed:@"OTIntertrial"];
    }
    else {
        return nil;
    }
}

@end
