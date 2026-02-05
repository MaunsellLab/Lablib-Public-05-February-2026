//
//  SRFMIdleState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMIdleState.h"

@implementation SRFMIdleState

- (void)stateAction {

	[[task dataController] setDataEnabled:NO];

}

- (NSString *)name;
{
    return @"SRFMIdle";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"SRFMStop"];
    }
	if ([task mode] != kTaskIdle) {
		return [[task stateSystem] stateNamed:@"SRFMIntertrial"];
    }
	else {
        return nil;
    }
}

@end
