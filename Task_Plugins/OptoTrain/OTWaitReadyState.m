//
//  OTWaitLeverDownState
//  OptoTrain
//
//  Copyright 2016. All rights reserved.
//

#import "OTWaitReadyState.h"
#import "OTUtilities.h"

@implementation OTWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"OTWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OTEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OTSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OTEndtrial"];
    }
    else {
        return nil;
    }
}

@end
