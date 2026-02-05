//
//  MTFPrestimState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFPrestimState.h"

@implementation MTFPrestimState

- (void)stateAction;
{
	[stimuli setCueSpot:NO location:kAttendedStim];
	[[task dataDoc] putEvent:@"preStimuli"];
//	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFInterstimMSKey]];
	expireTime = [LLSystemUtil timeFromNow:50];
}

- (NSString *)name {

    return @"MTFPrestim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTFFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTFStimulate"];
	}
	return nil;
}

@end
