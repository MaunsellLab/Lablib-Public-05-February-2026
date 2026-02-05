//
// TOReadyState.m
// TwoOpto
//
// Copyright 2016-2026 All rights reserved.
//

#import "TOReadyState.h"
#import "TOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TOReadyState

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:task.trial.preStimMS];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"TOReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TOStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
