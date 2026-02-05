//
//  SDTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTooFastState.h"
#import "SDUtilities.h"

#define alpha		((trial.validTrial) ? 10.0 : 20.0)
#define kBeta		2.0

@implementation SDTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  (int)[[task defaults] integerForKey:SDTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(fabs(trial.trialSide[trial.correctLoc].oriChangeDeg) / alpha) * kBeta)));
	if ((rand() % 100) < prob100) {
		gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
					[stimuli gaborWithIndex:(1 - trial.attendLoc)];
		[[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
	}
}

- (NSString *)name {

    return @"SDTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDFixateKey]) {
        if (![SDUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            tooFastBool = YES;
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        tooFastBool = YES;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"SDReact"];
	}
    return nil;
}

@end
