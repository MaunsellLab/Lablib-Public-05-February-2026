//
//  CRTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRTooFastState.h"
#import "CRUtilities.h"

#define alpha		((trial.validTrial) ? 5.0 : 10.0)
#define kBeta		2.0

@implementation CRTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  [[task defaults] integerForKey:CRTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 50.0 * exp(-exp(log(fabs(trial.orientationChangeDeg) / alpha) * kBeta));
	if ((rand() % 100) < prob100) {
		gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
					[stimuli gaborWithIndex:(1 - trial.attendLoc)];
		[[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}
}

- (NSString *)name {

    return @"CRTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    if ([[task defaults] boolForKey:CRFixateKey] && ![CRUtilities inWindow:fixWindow]) {   
        eotCode = kMyEOTBroke;
        return [[task stateSystem] stateNamed:@"CRSaccade"];;
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"CRReact"];
	}
    return nil;
}

@end
