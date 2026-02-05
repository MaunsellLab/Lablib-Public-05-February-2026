//
//  TRWaitLeverDownState
//  Transect
//
//  Copyright 2016. All rights reserved.
//

#import "TRWaitReadyState.h"
#import "TRUtilities.h"

@implementation TRWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"TRWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"TRSettle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    else {
        return nil;
    }
}

@end
