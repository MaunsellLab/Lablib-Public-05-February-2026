//
//  TOSettleState
//  TwoOpto
//
//  Copyright 2020-2021 All rights reserved.
//
#import "TOSettleState.h"
#import "TOUtilities.h"

@implementation TOSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"TOSettle";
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
        return [task.stateSystem stateNamed:@"TOReady"];
    }
    else {
        return nil;
    }
}

@end
