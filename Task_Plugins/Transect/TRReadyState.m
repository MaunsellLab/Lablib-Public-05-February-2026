//
// TRReadyState.m
// Transect
//
// Copyright 2016-2026 All rights reserved.
//

#import "TRReadyState.h"
#import "TRUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TRReadyState

- (void)stateAction;
{
    [task.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"TRReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"TREndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TRStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
