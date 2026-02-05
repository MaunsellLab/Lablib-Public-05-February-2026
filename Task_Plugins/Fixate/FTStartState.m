//
// FTStartState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTStartState.h"

@implementation FTStartState

- (void)stateAction;
{
    long longValue = 10000;
    [task.behaveMonitor startTrial:longValue];
}

- (NSString *)name {

    return @"Start";
}

- (LLState *)nextState;
{
    return [task.stateSystem stateNamed:@"Idle"];
}

@end
