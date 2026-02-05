//
//  CRIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRIdleState.h"

@implementation CRIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
    // do new instructions trials on restart
	blockStatus.instructDone = blockStatus.validPrimingDone = blockStatus.invalidPrimingDone = 0;
}

- (NSString *)name {

    return @"CRIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"CRStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"CRIntertrial"];
    }
	else {
        return nil;
    }
}

@end
