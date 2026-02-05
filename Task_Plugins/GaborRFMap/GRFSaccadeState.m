//
// GRFSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFSaccadeState.h"
#import "GRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation GRFSaccadeState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kGRFSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"GRFSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    if ([task.behaveMonitor inWindow:task.respWindow])  {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    return nil;
}

@end
