//
//  SRFMStartState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMStartState.h"

@implementation SRFMStartState

- (void)stateAction;
{
	initListFlag = NO;
	resetFlag = NO;
}

- (NSString *)name {

    return @"SRFM Start";
}

- (LLState *)nextState;
{
	return [[task stateSystem] stateNamed:@"SRFMIdle"];
}

@end
