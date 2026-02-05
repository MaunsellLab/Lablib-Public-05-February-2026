//
// FTStopState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTStopState.h"

@implementation FTStopState

- (void)stateAction;
{
}

- (NSString *)name;
{
    return @"Stop";
}

- (LLState *)nextState;
{
	return nil;
}

@end
