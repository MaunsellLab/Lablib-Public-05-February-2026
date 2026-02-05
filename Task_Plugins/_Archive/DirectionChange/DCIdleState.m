//
//  DCIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCIdleState.h"

@implementation DCIdleState

- (void)stateAction {

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
}

- (NSString *)name {

    return @"DCIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"DCStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"DCIntertrial"];
    }
	else {
        return nil;
    }
}

@end
