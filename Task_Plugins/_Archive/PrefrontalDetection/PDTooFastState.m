//
//  PDTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDTooFastState.h"
#import "PDUtilities.h"

#define alpha		((trial.validTrial) ? 10.0 : 20.0)
#define kBeta		2.0

@implementation PDTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  [[task defaults] integerForKey:PDTooFastMSKey];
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

    return @"PDTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([[task defaults] boolForKey:PDFixateKey]) {
        if (![PDUtilities inWindow:fixWindow]) {
            isSaccadeTooFast = YES;
            return [[task stateSystem] stateNamed:@"PDSaccade"];
//            eotCode = kEOTBroke;
//            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kTooFast;
        return [[task stateSystem] stateNamed:@"PDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"PDReact"];
	}
    return nil;
}

@end
