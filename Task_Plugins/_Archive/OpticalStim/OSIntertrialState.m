//
//  OSIntertrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OSIntertrialState.h"
#import "UtilityFunctions.h"

@implementation OSIntertrialState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OSIntertrialMSKey]];
	eotCode = kEOTCorrect;							// Default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	
	[stimuli erase];								// clear any blanked screen
	trial.stimulusIndex = [trialBlock nextTrialIndex];
	if (trial.stimulusIndex < 0) {		// no trials remaining
		[task setMode:kTaskIdle];
		return;
	}
	
	trial.stimulusType = [[task defaults] integerForKey:OSStimTypeKey];
	trial.stimulusValue = valueFromIndex(trial.stimulusIndex, getStimParams(trial.stimulusType));
	trial.stimulusInterval = rand() % 2;

// update the fixtation and response windows

    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OSFixWindowWidthDegKey]];
	[respWindows[kFirst] setAzimuthDeg:[[task defaults] floatForKey:OSRespWindow0AziKey]];
	[respWindows[kFirst] setElevationDeg:[[task defaults] floatForKey:OSRespWindow0EleKey]];
	[respWindows[kSecond] setAzimuthDeg:[[task defaults] floatForKey:OSRespWindow1AziKey]];
	[respWindows[kSecond] setElevationDeg:[[task defaults] floatForKey:OSRespWindow1EleKey]];

	trial.respAziDeg = [respWindows[trial.stimulusInterval] azimuthDeg];
	trial.respEleDeg = [respWindows[trial.stimulusInterval] elevationDeg];
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"Starttrial"];
    }
    return nil;
}

@end
