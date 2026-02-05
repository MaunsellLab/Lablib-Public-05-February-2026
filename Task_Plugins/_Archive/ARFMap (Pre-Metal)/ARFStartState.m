//
//  ARFStartState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFStartState.h"

@implementation ARFStartState

- (void)stateAction;
{
}

- (NSString *)name {

    return @"ARFStart";
}

- (LLState *)nextState {

	return [[task stateSystem] stateNamed:@"ARFIdle"];
}

@end
