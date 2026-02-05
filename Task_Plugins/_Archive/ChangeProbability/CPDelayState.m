//
//  CPPreSampleState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPDelayState.h"
#import "CPUtilities.h"

@implementation CPDelayState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPDelayTimeMSKey]];
}

- (NSString *)name {

    return @"Delay";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:CPFixateKey] && ![CPUtilities inWindow:fixWindow]) {
		eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Test"];
	}
	return nil;
}

@end
