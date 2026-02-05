//
// MTOSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOSaccadeState.h"
#import "MTOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTOSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMTOSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTOSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    if ([task.behaveMonitor inAnyWindow:task.respWindows])  {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    return nil;
}

@end
