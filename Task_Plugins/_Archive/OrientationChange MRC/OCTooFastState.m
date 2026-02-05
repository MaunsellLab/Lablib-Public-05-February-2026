//
//  OCTooFastState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCTooFastState.h"
#import "UtilityFunctions.h"
#import "OCUtilities.h"

#define alpha		((trial.validTrial) ? 2.5 : 5.0)
#define kBeta		2.0

@implementation OCTooFastState

- (void)stateAction;
{
	float prob100;
	int tooFastMS;
	LLGabor *gabor;
	
	[[task dataDoc] putEvent:@"tooFast"];
	tooFastMS =  [[task defaults] integerForKey:OCTooFastMSKey];
	expireTime = [LLSystemUtil timeFromNow:tooFastMS];
					
// Here we instruct the fake monkey to respond, using appropriate psychophysics.

	prob100 = 100.0 - 50.0 * exp(-exp(log(fabs(trial.orientationChangeDeg) / alpha) * kBeta));
	if ((rand() % 100) < prob100) {
		gabor = (trial.validTrial) ? [stimuli gaborWithIndex:trial.attendLoc] :
					[stimuli gaborWithIndex:(1 - trial.attendLoc)];
		[[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
        NSLog(@"Synthetic Response");
	}
}

- (NSString *)name {

    return @"OCTooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:OCFixateKey]) {
		eotCode = kMyEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	else {
		if (![OCUtilities inWindow:fixWindow]) {   // too fast reaction
			eotCode = kMyEOTBroke;
			return [[task stateSystem] stateNamed:@"OCSaccade"];;
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"OCReact"];
	}
    return nil;
}

@end
