//
//  ARFStopState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFStopState.h"

@implementation ARFStopState

- (void)stateAction;
{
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
