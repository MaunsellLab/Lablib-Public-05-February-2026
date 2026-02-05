//
//  STCSettleState
//  Staircase
//
//  Copyright 2016-2021 All rights reserved.
//

#import "STCSettleState.h"
#import "STCUtilities.h"

@implementation STCSettleState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.settleMS];
}

- (NSString *)name;
{
    return @"STCSettle";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"STCEndtrial"];;
    }
//    if (task.behaveMonitor.state == kBehaveStateResponded) {
//        return [task.stateSystem stateNamed:@"STCWaitReady"];
//    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"STCReady"];
    }
    else {
        return nil;
    }
}

@end
