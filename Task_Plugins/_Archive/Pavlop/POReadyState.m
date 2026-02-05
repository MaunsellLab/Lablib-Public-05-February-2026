//
// POReadyState.m
// Pavlop
//
// Copyright 2016-2025 All rights reserved.
//

#import "POReadyState.h"
#import "POUtilities.h"

@implementation POReadyState

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"POReady";
}

// We use the LLBehavMonitor to record trials and stimulus times and to collect the responses from the animal,
// but once we get through the settle period at the start of the time, we don't consider responses as trial
// ending.  The first response will advance us to kBehaveStateDone, but we continue on, collecting all further
// responses until we complete the stimulus and reward presentations.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"POEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"POStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
