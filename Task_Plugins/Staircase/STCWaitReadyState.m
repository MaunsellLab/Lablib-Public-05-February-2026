//
//  STCWaitReadyState
//  Staircase
//
//  Copyright 2016-2021. All rights reserved.
//

#import "STCWaitReadyState.h"
#import "STCUtilities.h"

@implementation STCWaitReadyState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitReady"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name;
{
    return @"STCWaitReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];;
    }
    if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"STCReady"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    else {
        return nil;
    }
}

@end
