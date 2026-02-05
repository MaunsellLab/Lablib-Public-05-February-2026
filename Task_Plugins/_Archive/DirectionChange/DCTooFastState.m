//
//  DCTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCTooFastState.h"
#import "UtilityFunctions.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation DCTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  [[task defaults] integerForKey:DCTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 50.0 * exp(-exp(log(trial.directionChangeDeg / kAlpha) * kBeta));
	if ((rand() % 100) < prob100) {
		[[task synthDataDevice] setEyeTargetOn:azimuthAndElevationForStim()];
	}
}

- (NSString *)name {

    return @"DCTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:DCFixateKey]) {
		eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	else {
		if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {   // too fast reaction
			eotCode = kEOTBroke;
			return [[task stateSystem] stateNamed:@"DCSaccade"];;
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"DCReact"];
	}
    return nil;
}

@end
