//
//  OCPrestimState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCPrestimState.h"

@implementation OCPrestimState

- (void)stateAction;
{
	[stimuli setCueSpot:NO location:trial.attendLoc];
	[[task dataDoc] putEvent:@"preStimuli"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCPrestimMSKey]];
}

- (NSString *)name {

    return @"OCPrestim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:OCFixateKey] && brokeFixation(fixWindow, fixStartDeg)) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"OCStimulate"];;
	}
	return nil;
}

@end
