//
//  TOBlockedState.m
//  TwoOpto
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "TOBlockedState.h"
#import "TOUtilities.h"

@implementation TOBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"TOBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"TOWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    return nil; 
}

@end
