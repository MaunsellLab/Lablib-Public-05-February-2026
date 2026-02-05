//
//  TOWaitLeverDownState
//  TwoOpto
//
//  Copyright 2016. All rights reserved.
//

#import "TOWaitReadyState.h"
#import "TOUtilities.h"

@implementation TOWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"TOWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"TOSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    else {
        return nil;
    }
}

@end
