//
//  CUPrestimState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUPrestimState.h"

@implementation CUPrestimState

- (void)stateAction;
{
	[stimuli setCueSpot:NO location:trial.attendLoc];
	[[task dataDoc] putEvent:@"preStimuli"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CUPrestimMSKey]];
}

- (NSString *)name {

    return @"CUPrestim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:CUFixateKey] && brokeFixation(fixWindow, fixStartDeg)) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"CUStimulate"];;
	}
	return nil;
}

@end
