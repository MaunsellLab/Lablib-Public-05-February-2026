//
//  SDIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDIdleState.h"

@implementation SDIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
//	blockStatus.validInstructDone = 0;
//    blockStatus.invalidInstructDone = 0;
}

- (NSString *)name {

    return @"SDIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"SDStop"];
    }
	if (!([task mode] == kTaskIdle)) {
		return [[task stateSystem] stateNamed:@"SDIntertrial"];
    }
	else {
        return nil;
    }
}

@end
