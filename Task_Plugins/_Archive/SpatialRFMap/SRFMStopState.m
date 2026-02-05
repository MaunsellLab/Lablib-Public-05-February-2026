//
//  SRFMStopState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMStopState.h"

@implementation SRFMStopState

- (void)stateAction;
{
}

- (NSString *)name;
{
    return @"SRFMStop";
}

- (LLState *)nextState;
{
	return nil;
}

@end
