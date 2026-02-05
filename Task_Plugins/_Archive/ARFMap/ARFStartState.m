//
// ARFStartState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFStartState.h"

@implementation ARFStartState

- (void)stateAction;
{
   NSLog(@"State: ARFStart**************************");
}

- (NSString *)name {

    return @"ARFStart";
}

- (LLState *)nextState {

	return [[task stateSystem] stateNamed:@"ARFIdle"];
}

@end
