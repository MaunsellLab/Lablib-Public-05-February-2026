//
//  OCTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCTooFastState.h"
#import "UtilityFunctions.h"

#define alpha				(((trial.taskType == kOri) ? 5.0 : 0.2) * ((trial.validTrial) ? 1.0 : 1.5))
#define kBeta				2.0
#define latencyS			((0.200 + (rand() % 300) / 1000.0) + ((trial.validTrial) ? 0 : 0.100))

@implementation OCTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  (int)[[task defaults] integerForKey:OCTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 100.0 * exp(-exp(log(fabs(trial.change) / alpha) * kBeta));
	if ((rand() % 100) < prob100) {
		[[task synthDataDevice] setNextSaccadeTimeS:([LLSystemUtil getTimeS] + latencyS)];
        gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
					[stimuli gaborWithIndex:(1 - trial.attendLoc)];
        [[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}
}

- (NSString *)name {

    return @"OCTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:OCFixateKey]) {
        if (keyboardDetect > -1) {
            eotCode = kMyEOTBroke;
            return [[task stateSystem] stateNamed:@"Endtrial"];
        }
	}
	else {
		if (brokeFixation(fixWindow, fixStartDeg)) {                     // too fast reaction
			eotCode = kMyEOTBroke;
			return [[task stateSystem] stateNamed:@"OCSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"OCReact"];
	}
    return nil;
}

@end
