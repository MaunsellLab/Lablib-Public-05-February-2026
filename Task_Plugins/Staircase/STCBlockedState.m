//
//  STCBlockedState.m
//  Staircase
//
//  Copyright (c) 2018-2021 All rights reserved.
//

#import "STCBlockedState.h"
#import "STCUtilities.h"

@implementation STCBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"STCBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];;
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];;
    }
    if (task.behaveMonitor.state == kBehaveStateResponded) {
        return [task.stateSystem stateNamed:@"STCWaitReady"];
    }
    return nil;
}

@end
