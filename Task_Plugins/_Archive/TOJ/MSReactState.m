//
//  MSReactState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSReactState.h"


@implementation MSReactState

- (void)stateAction {

	double prob100, alpha, beta, factor;
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSRespTimeMSKey] -
                    [[task defaults] integerForKey:MSTooFastMSKey]];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

//	alpha = 10.0;
	alpha= 100;
	beta = 2.0;
	//prob100 = 100.0 - 50.0 * exp(-exp(log(trial.stimulusValue / alpha) * beta));
	//prob100 = (trial.SOAMS==0) ? 50 : 100.0 - 50.0 * exp(-exp(log((float)1/abs(trial.SOAMS) / alpha) * beta));
	prob100 = (trial.SOAMS==0) ? 50 : 100.0 - 50.0 * exp(-exp(log(abs(trial.SOAMS) / alpha) * beta));
	
	//NSLog(@"from 10 I have %f ",100-50*exp(-exp(log(10/alpha)*beta)));
	//NSLog(@"from 200 I have %f ",100-50*exp(-exp(log(200/alpha)*beta)));

	//NSLog(@"my calculated value is %f ", (float)1/abs(trial.SOAMS));

	factor = ((rand() % 100) < prob100) ? 1 : -1;
	//NSLog(@"prob100 is %f, factor is %f,trial.stimulusValue is %2.2f, trial.SOAMS is %d ", prob100, factor, trial.stimulusValue,trial.SOAMS);
//    [[task synthDataDevice] setEyeTargetOn:
//			NSMakePoint(factor * trial.respAziDeg, factor * trial.respEleDeg)];
}

- (NSString *)name {

    return @"React";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
//	if (![[task defaults] boolForKey:MSFixateKey]) {
//		eotCode = kEOTCorrect;
//		return [[task stateSystem] stateNamed:@"Endtrial"];
//	}
//	else {
//		if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {   // started a saccade
//			return [[task stateSystem] stateNamed:@"Saccade"];
//		}
//	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed; //CHANGEZ
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
