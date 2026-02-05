//
//  MTFReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFReactState.h"
#import "UtilityFunctions.h"

#define kAlpha		10.0
#define kBeta		5.0

@implementation MTFReactState

- (void)stateAction;
{
	float prob100;
	float value = (trial.experimentType == kExpAttend) ? 
				fabs(trial.directionChangeDeg) : trial.targetCoherencePC;
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFRespTimeMSKey]];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 * (1.0 - exp(-exp(log((value) / kAlpha) * kBeta)));
	if ((rand() % 100) < prob100) {
		[[task synthDataDevice] setEyeTargetOn:azimuthAndElevationForStimIndex(kAttendedStim)];
	}
}

- (NSString *)name {

    return @"MTFReact";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:MTFFixateKey]) {
		eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"MTFSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
