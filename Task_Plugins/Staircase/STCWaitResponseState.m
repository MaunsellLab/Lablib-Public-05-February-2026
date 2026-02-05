//
// STCWaitResponseState.m
// Staircase
// Copyright 2018-2026 All rights reserved.
//

#import "STCWaitResponseState.h"
#import "STCUtilities.h"

@implementation STCWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
//    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS + 100];   // extra for data collection 
}

- (NSString *)name;
{
    return @"STCWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    return nil;
}

@end
