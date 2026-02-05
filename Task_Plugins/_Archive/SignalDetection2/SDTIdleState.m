//
//  SDTIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTIdleState.h"

@implementation SDTIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
//	blockStatus.validInstructDone = 0;
//    blockStatus.invalidInstructDone = 0;
}

- (NSString *)name {

    return @"SDTIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"SDTStop"];
    }
	if (!([task mode] == kTaskIdle)) {
		return [[task stateSystem] stateNamed:@"SDTIntertrial"];
    }
	else {
        return nil;
    }
}

@end
