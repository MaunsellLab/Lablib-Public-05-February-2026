//
//  TRBlockedState.m
//  Transect
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "TRBlockedState.h"
#import "TRUtilities.h"

@implementation TRBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"TRBlocked";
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
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    return nil; 
}

@end
