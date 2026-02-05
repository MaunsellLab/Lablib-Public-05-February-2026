//
// OMReadyState.m
// OptoMap
//
// Copyright 2016-2025 All rights reserved.
//

#import "OMReadyState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OMReadyState

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"OMReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OMStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
