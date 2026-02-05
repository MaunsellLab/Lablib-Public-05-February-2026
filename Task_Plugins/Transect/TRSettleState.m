//
//  TRSettleState
//  Transect
//
//  Copyright 2020-2021 All rights reserved.
//
#import "TRSettleState.h"
#import "TRUtilities.h"

@implementation TRSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"TRSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"TRWaitReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TRReady"];
    }
    else {
        return nil;
    }
}

@end
