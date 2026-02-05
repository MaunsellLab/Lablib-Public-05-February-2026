//
//  OMWaitLeverDownState
//  OptoMap
//
//  Copyright 2016. All rights reserved.
//

#import "OMWaitReadyState.h"
#import "OMUtilities.h"

@implementation OMWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"OMWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OMSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    else {
        return nil;
    }
}

@end
