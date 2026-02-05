//
// GARFSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFSaccadeState.h"
#import "GARFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation GARFSaccadeState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kGARFSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"GARFSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    if ([task.behaveMonitor inWindow:task.respWindow])  {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    return nil;
}

@end
