//
//  SQBlockedState.m
//  StimQuench
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "SQBlockedState.h"
#import "SQUtilities.h"

@implementation SQBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"SQBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"SQWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    return nil; 
}

@end
