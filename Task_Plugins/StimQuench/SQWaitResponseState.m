//
// SQWaitResponseState.m
// StimQuench
// Copyright 2016-2026 All rights reserved.
//

#import "SQWaitResponseState.h"
#import "SQUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation SQWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
//    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS];
}

- (NSString *)name;
{
    return @"SQWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady && !task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    return nil;
}

@end
