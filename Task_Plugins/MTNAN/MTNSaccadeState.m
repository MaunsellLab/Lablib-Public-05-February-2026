//
//  MTNSaccadeState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTNSaccadeState.h"
#import "MTNUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTNSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [task.digitalOut outputEventName:@"saccade" withData:0.0];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kMTNSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTNSaccade";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    if ([task.behaveMonitor inAnyWindow:task.respWindows])  {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        task.behaveMonitor.eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    return nil;
}

@end
