//
// OTReadyState.m
// OptoTrain
//
// Copyright 2016-2026 All rights reserved.
//

#import "OTReadyState.h"
#import "OTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OTReadyState

- (void)stateAction;
{
    [OTTask.behaveMonitor markPrestimStart];
    expireTime = [LLSystemUtil timeFromNow:OTTask.pT->preStimMS];
    [OTTask playSoundNamed:@"fixate"];
}

- (NSString *)name;
{
    return @"OTReady";
}

- (LLState *)nextState;
{
    if (OTTask.mode == kTaskIdle || OTTask.behaveMonitor.state == kBehaveStateDone) {
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [OTTask.stateSystem stateNamed:@"OTStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
