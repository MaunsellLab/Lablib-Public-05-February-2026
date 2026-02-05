//
//  SDRIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRIdleState.h"

@implementation SDRIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
//	blockStatus.validInstructDone = 0;
//    blockStatus.invalidInstructDone = 0;
}

- (NSString *)name {

    return @"SDRIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"SDRStop"];
    }
	if (!([task mode] == kTaskIdle)) {
		return [[task stateSystem] stateNamed:@"SDRIntertrial"];
    }
	else {
        return nil;
    }
}

@end
