//
//  OMSettleState
//  OptoMap
//
//  Copyright 2020-2021 All rights reserved.
//
#import "OMSettleState.h"
#import "OMUtilities.h"

@implementation OMSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"OMSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OMWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OMReady"];
    }
    else {
        return nil;
    }
}

@end
