//
//  MTCSaccadeState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCSaccadeState.h"
#import "MTCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTCSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMTCSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTCSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    if ([task.behaveMonitor inAnyWindow:task.respWindows])  {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    return nil;
}

@end
