//
// OTWaitResponseState.m
// OptoTrain
// Copyright 2016-2026 All rights reserved.
//

#import "OTWaitResponseState.h"
#import "OTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OTWaitResponseState

- (void)stateAction;
{
    [OTTask.dataDoc putEvent:@"waitResponse"];
}

- (NSString *)name;
{
    return @"OTWaitResponse";
}

- (LLState *)nextState;
{
    if (OTTask.mode == kTaskIdle) {                            // switched to idle
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    if (OTTask.behaveMonitor.state != kBehaveStateReady && !OTTask.behaveMonitor.doFreeRun) {
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    return nil;
}

@end
