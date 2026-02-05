//
// RFFixonState.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFFixonState.h"
#import "RFUtilities.h"

@implementation RFFixonState

- (void)stateAction;
{
    [stimuli setFixSpot:YES];
    [task.dataDoc putEvent:@"fixOn"];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"RFFixon";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"RFEndTrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"RFEndTrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"Fixate"];
    }
    else {
        return nil;
    }
}

@end
