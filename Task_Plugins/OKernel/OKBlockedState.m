//
//  OKBlockedState.m
//  OKernel
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "OKBlockedState.h"
#import "OKUtilities.h"

@implementation OKBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"OKBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKWaitReady"];
    }
    return nil; 
}

@end
