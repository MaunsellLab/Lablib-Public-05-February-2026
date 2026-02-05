//
//  PDIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDIdleState.h"

@implementation PDIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
    [[task dataController] stopDevice];                                     // *** New from Bram's code V4CAN
//	blockStatus.validInstructDone = 0;
//    blockStatus.invalidInstructDone = 0;
}

- (NSString *)name {

    return @"PDIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"PDStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"PDIntertrial"];
    }
	else {
        return nil;
    }
}

@end
