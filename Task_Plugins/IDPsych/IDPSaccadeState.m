//
// IDPSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPSaccadeState.h"
#import "IDPUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDPSaccadeState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDPSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"IDPSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    if ([task.behaveMonitor inAnyWindow:task.respWindows])  {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    return nil;
}

@end
