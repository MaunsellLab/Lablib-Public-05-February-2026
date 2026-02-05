//
//  MRIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRIdleState.h"

@implementation MRIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
}

- (NSString *)name {

    return @"MRIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"MRStop"];
    }
	if (![task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MRIntertrial"];
    }
	else {
        return nil;
    }
}

@end
