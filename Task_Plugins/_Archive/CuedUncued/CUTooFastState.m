//
//  CUTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUTooFastState.h"
#import "CUUtilityFunctions.h"

#define alpha       ((trial.attendLoc < kCueBoth) ? ((trial.attendLoc == trial.correctLoc) ? 5.0 : 15.0) : 10.0)
#define kBeta       2.0
#define latencyS    ((0.200 + (rand() % 300) / 1000.0) + ((trial.validTrial) ? 0 : 0.100))

@implementation CUTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  [[task defaults] integerForKey:CUTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 100.0 * exp(-exp(log(fabs(trial.change) / alpha) * kBeta));
	if ((rand() % 100) < prob100) {
		[[task synthDataDevice] setNextSaccadeTimeS:([LLSystemUtil getTimeS] + latencyS)];
        gabor = [stimuli gaborWithIndex:trial.correctLoc];
        [[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}
}

- (NSString *)name {

    return @"CUTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:CUFixateKey]) {
        if (keyboardDetect > -1) {
            eotCode = kMyEOTBroke;
            return [[task stateSystem] stateNamed:@"Endtrial"];
        }
	}
	else {
		if (brokeFixation(fixWindow, fixStartDeg)) {                     // too fast reaction
			eotCode = kMyEOTBroke;
			return [[task stateSystem] stateNamed:@"CUSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"CUReact"];
	}
    return nil;
}

@end
