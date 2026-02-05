//
//  MTFIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFIdleState.h"

@implementation MTFIdleState

- (void)stateAction {

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	blockStatus.instructsDone = 0;		// Do instruction trials after a pause
}

- (NSString *)name {

    return @"MTFIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"MTFStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTFIntertrial"];
    }
	else {
        return nil;
    }
}

@end
