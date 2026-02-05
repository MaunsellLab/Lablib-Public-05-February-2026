//
//  OKPWaitReadyState
//  OKPPower
//
//  Copyright 2016. All rights reserved.
//

#import "OKPWaitReadyState.h"
#import "OKPUtilities.h"

@implementation OKPWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"OKPWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKPSettle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    else {
        return nil;
    }
}

@end
