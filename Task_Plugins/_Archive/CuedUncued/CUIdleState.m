//
//  CUIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUIdleState.h"

@implementation CUIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	blockStatus.instructDone = 0;					// do new instructions trials on restart
}

- (NSString *)name {

    return @"CUIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"CUStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"CUIntertrial"];
    }
	else {
        return nil;
    }
}

@end
