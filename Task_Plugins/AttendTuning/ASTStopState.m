//
// ASTStopState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTStopState.h"

@implementation ASTStopState

- (void)stateAction;
{
}

- (NSString *)name;
{
    return @"ASTStop";
}

- (LLState *)nextState;
{
	return nil;
}

@end
