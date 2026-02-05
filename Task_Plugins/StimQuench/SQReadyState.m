//
// SQReadyState.m
// StimQuench
//
// Copyright 2016-2026 All rights reserved.
//

#import "SQReadyState.h"
#import "SQUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation SQReadyState

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"SQReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"SQEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SQStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
