//
// OMWaitResponseState.m
// OptoMap
// Copyright 2016-2025 All rights reserved.
//

#import "OMWaitResponseState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OMWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS];

}

- (NSString *)name;
{
    return @"OMWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady && !task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    return nil;
}

@end
