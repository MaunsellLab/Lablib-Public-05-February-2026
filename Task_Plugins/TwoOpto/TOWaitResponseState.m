//
// TOWaitResponseState.m
// TwoOpto
// Copyright 2016-2026 All rights reserved.
//

#import "TOWaitResponseState.h"
#import "TOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TOWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS];

}

- (NSString *)name;
{
    return @"TOWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady && !task.behaveMonitor.doFreeRun) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    return nil;
}

@end
