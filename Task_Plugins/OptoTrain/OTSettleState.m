//
//  OTSettleState
//  OptoTrain
//
//  Copyright 2020-2021 All rights reserved.
//
#import "OTSettleState.h"
#import "OTUtilities.h"

@implementation OTSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"OTSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OTEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OTWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OTReady"];
    }
    else {
        return nil;
    }
}

@end
