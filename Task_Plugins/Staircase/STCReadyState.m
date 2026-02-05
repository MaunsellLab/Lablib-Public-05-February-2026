//
// STCReadyState.m
// Staircase
//
// Copyright 2018-2026 All rights reserved.
//

#import "STCReadyState.h"
#import "STCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation STCReadyState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:STCTrial.preStimMS];
    [task.behaveMonitor markPrestimStart];
    [task.dataDoc putEvent:@"startPrestim"];
    if (task.behaveMonitor.monitoredBehavior != kLick) {
        [task playSoundNamed:@"fixate"];
    }
}

- (NSString *)name;
{
    return @"STCReady";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"STCStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
