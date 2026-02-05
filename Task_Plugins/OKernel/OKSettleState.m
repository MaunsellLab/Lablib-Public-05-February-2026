//
//  OKSettleState
//  OKernel
//
//  Copyright 2016-2021 All rights reserved.
//

#import "OKSettleState.h"

@implementation OKSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"OKSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKReady"];
    }
    else {
        return nil;
    }
}

@end
