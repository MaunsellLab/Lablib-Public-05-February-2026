//
//  SQSettleState
//  StimQuench
//
//  Copyright 2020-2021 All rights reserved.
//
#import "SQSettleState.h"
#import "SQUtilities.h"

@implementation SQSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"SQSettle";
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
        return [task.stateSystem stateNamed:@"SQReady"];
    }
    else {
        return nil;
    }
}

@end
