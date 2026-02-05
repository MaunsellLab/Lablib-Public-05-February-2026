//
//  OKPSettleState
//  OKPPower
//
//  Copyright 2016-2021 All rights reserved.
//

#import "OKPSettleState.h"

@implementation OKPSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"OKPSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    if (task.behaveMonitor.state != kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKPWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKPReady"];
    }
    else {
        return nil;
    }
}

@end
