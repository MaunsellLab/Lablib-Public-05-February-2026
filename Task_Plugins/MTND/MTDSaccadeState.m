//
// MTDSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDSaccadeState.h"
#import "MTDUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTDSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMTDSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTDSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    if ([task.behaveMonitor inWindow:task.respWindow])  {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    return nil;
}

@end
