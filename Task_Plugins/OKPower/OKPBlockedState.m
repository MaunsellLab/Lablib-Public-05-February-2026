//
//  OKPBlockedState.m
//  OKPPower
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "OKPBlockedState.h"
#import "OKPUtilities.h"

@implementation OKPBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"OKPBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKPWaitReady"];
    }
    return nil; 
}

@end
