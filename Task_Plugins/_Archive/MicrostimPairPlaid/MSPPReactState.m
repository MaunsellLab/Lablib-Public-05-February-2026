//
//  MSPPReactState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPReactState.h"

@implementation MSPPReactState

- (void)stateAction {

	double prob100, prob0, prob1, alpha, beta, factor;
	
	selectedInterval = kNoIntervalSelected;
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPRespTimeMSKey] -
                    [[task defaults] integerForKey:MSPPTooFastMSKey]];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	alpha = 10.0;
	beta = 4.0;
	prob0 = 1.0 - exp(-exp(log(trial.stimulusValue0 / alpha) * beta));
	prob1 = 1.0 - exp(-exp(log(trial.stimulusValue1 / alpha) * beta));
	prob100 = 50.0 + 50.0 * (1.0 - ((1.0 - prob0) * (1.0 - prob1)));
	factor = ((rand() % 101) < prob100) ? 1 : -1;
    [[task synthDataDevice] setEyeTargetOn:
			NSMakePoint(factor * trial.respAziDeg, factor * trial.respEleDeg)];
}

- (NSString *)name {

    return @"React";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:MSPPFixateKey]) {
		if (![[task defaults] boolForKey:MSPPKeyResponsesKey]) {
			selectedInterval = trial.stimulusInterval;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		else if (selectedInterval >= 0) {
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"Saccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
