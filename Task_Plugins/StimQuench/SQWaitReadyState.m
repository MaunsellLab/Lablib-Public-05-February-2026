//
//  SQWaitLeverDownState
//  StimQuench
//
//  Copyright 2016. All rights reserved.
//

#import "SQWaitReadyState.h"
#import "SQUtilities.h"

@implementation SQWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"SQWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"SQSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    else {
        return nil;
    }
}

@end
