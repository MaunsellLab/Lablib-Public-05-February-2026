//
//  CPPreSampleState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPPreSampleState.h"
#import "CPUtilities.h"

@implementation CPPreSampleState

- (void)stateAction;
{
	[stimuli setCueSpot:NO location:trial.relevantProb];
	[[task dataDoc] putEvent:@"preStimuli"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPPreSampleMSKey]];
}

- (NSString *)name {

    return @"PreSample";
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
		return [[task stateSystem] stateNamed:@"Sample"];
	}
	return nil;
}

@end
