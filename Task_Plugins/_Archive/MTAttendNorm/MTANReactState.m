//
//  MTANReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANReactState.h"
#import "UtilityFunctions.h"

#define kAlpha		10.0
#define kBeta		2.0

@implementation MTANReactState

- (void)stateAction;
{
	float prob100;
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANRespTimeMSKey] -
                    [[task defaults] integerForKey:MTANTooFastMSKey]];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 100.0 * exp(-exp(log(trial.targetDirectionChangesDeg[trial.attendState] / kAlpha) * kBeta));
	if ((rand() % 100) < prob100) {
		[[task synthDataDevice] setEyeTargetOn:azimuthAndElevationForStimIndex(trial.attendLoc)];
	}
}

- (NSString *)name {

    return @"React";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:MTANFixateKey]) {		// no fixation requirement, give a reward
		eotCode = extendedEotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {   // started a saccade after target onset
			return [[task stateSystem] stateNamed:@"Saccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {				// never reaponded: fail
		eotCode = extendedEotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
