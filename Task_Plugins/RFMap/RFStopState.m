//
// RFStopState.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFStopState.h"

@implementation RFStopState

- (void)stateAction;
{
}

- (NSString *)name;
{
    return @"RFStop";
}

- (LLState *)nextState;
{
	return nil;
}

@end
