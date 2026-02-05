//
// MTSSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSSaccadeState.h"
#import "MTSUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTSSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMTSSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTSSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    if ([task.behaveMonitor inWindow:task.respWindow])  {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    return nil;
}

@end
