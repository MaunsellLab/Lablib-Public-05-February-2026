//
// TRWaitResponseState.m
// Transect
// Copyright 2016-2026 All rights reserved.
//

#import "TRWaitResponseState.h"
#import "TRUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TRWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS];
}

- (NSString *)name;
{
    return @"TRWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady && !task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    return nil;
}

@end
