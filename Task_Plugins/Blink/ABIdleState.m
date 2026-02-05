//
// ABIdleState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "ABIdleState.h"

@implementation ABIdleState

- (void)stateAction;
{
    [abTask.dataController disableData];
    [abTask.dataController disableDevices];
    [abTask.dataController stopDevices];
}

- (NSString *)name;
{
    return @"ABIdle";
}

- (LLState *)nextState {

    if (abTask.mode == kTaskEnding) {
        return [abTask.stateSystem stateNamed:@"ABStop"];
    }
    if (abTask.mode != kTaskIdle) {
        return [abTask.stateSystem stateNamed:@"ABStartStim"];
    }
    else {
        return nil;
    }
}

@end
