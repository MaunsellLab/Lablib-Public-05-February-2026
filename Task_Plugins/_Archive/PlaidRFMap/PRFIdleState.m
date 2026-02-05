//
// PRFIdleState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFIdleState.h"
#import "PRFUtilities.h"

@implementation PRFIdleState

- (void)stateAction;
{
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [PRFUtilities setLeaderStimRemaining];
}

- (NSString *)name {

    return @"PRFIdle";
}

- (LLState *)nextState {

    if (!(task.mode == kTaskIdle)) {
        return [task.stateSystem stateNamed:@"PRFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
