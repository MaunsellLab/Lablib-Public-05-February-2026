//
//  POWaitLeverDownState
//  Pavlop
//
//  Copyright 2016. All rights reserved.
//

#import "POWaitReadyState.h"
#import "POUtilities.h"

@implementation POWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"POWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"POEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"POSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"POEndtrial"];
    }
    else {
        return nil;
    }
}

@end
