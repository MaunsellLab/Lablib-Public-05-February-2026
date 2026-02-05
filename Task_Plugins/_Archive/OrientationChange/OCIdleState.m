//
//  OCIdleState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCIdleState.h"

@implementation OCIdleState

- (void)stateAction;
{
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	blockStatus.instructDone = 0;					// do new instructions trials on restart
}

- (NSString *)name {

    return @"OCIdle";
}

- (LLState *)nextState {

	if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"OCStop"];
    }
	if (!([task mode] == kTaskIdle)) {
		return [[task stateSystem] stateNamed:@"OCIntertrial"];
    }
	else {
        return nil;
    }
}

@end
