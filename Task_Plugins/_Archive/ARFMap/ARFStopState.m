//
// ARFStopState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFStopState.h"

@implementation ARFStopState

- (void)stateAction;
{
NSLog(@"State: ARFStop");
}

- (NSString *)name;
{
    return @"ARFStop";
}

- (LLState *)nextState;
{
	return nil;
}

@end
