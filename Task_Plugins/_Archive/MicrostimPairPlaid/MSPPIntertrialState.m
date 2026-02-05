//
//  MSPPIntertrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPIntertrialState.h"
#import "UtilityFunctions.h"

#define kMinTrials			3

@implementation MSPPIntertrialState

- (void)stateAction;
{
	long interval;
	float pFirst, fractions[kIntervals];
	StimParams *pParams;
	
	trial.stimulusType = [[task defaults] integerForKey:MSPPStimTypeKey];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPIntertrialMSKey]];
	eotCode = kEOTCorrect;							// Default eot code is correct
	selectedInterval = kNoInterval;
	brokeDuringStim = NO;							// flag for fixation break during stimulus presentation	
	[stimuli erase];								// clear any remaining stimuli
	if ((trial.stimulusIndex = [trialBlock nextTrialIndex]) < 0) {		// no trials remaining
		[task setMode:kTaskIdle];
		return;
	}
	pParams = getStimParams(trial.stimulusType);
	trial.stimulusIndex0 = trial.stimulusIndex / pParams[1].levels;
	trial.stimulusIndex1 = trial.stimulusIndex % pParams[1].levels;
	trial.stimulusValue0 = valueFromIndex(trial.stimulusIndex0, &pParams[0]);
	trial.stimulusValue1 = valueFromIndex(trial.stimulusIndex1, &pParams[1]);
	trial.dominantIndex = MAX(trial.stimulusIndex0, trial.stimulusIndex1);

	// Decide which interval will contain the stimulus
	
	if (![[task defaults] boolForKey:MSPPIntervalProbKey] ||
		(stimulusTotals[kFirstInterval][trial.stimulusIndex0][trial.stimulusIndex1] +
						stimulusTotals[kSecondInterval][trial.stimulusIndex0][trial.stimulusIndex1] < kMinTrials)) {
		trial.stimulusInterval = rand() % 2;
	}
	else {
		for (interval = kFirstInterval; interval < kIntervals; interval++) {
			if (stimulusTotals[interval][trial.stimulusIndex0][trial.stimulusIndex1] == 0) {
				fractions[interval] = 0;
			}
			else {
				fractions[interval] = stimulusCorrects[interval][trial.stimulusIndex0][trial.stimulusIndex1] / 
						(float)stimulusTotals[interval][trial.stimulusIndex0][trial.stimulusIndex1];
			}
		}
		pFirst = (fractions[kSecondInterval] - fractions[kFirstInterval]) / 2.0 + 0.5;
		trial.stimulusInterval = (rand() % 10000) >= (10000 * pFirst);
	/*	NSLog(@"stim indices %d %d; fractions: %.2f (%d) %.2f (%d), P0 %.2f P1 %.2f interval %d",
			  trial.stimulusIndex0, trial.stimulusIndex1,
			fractions[kFirstInterval], 
			  stimulusTotals[kFirstInterval][trial.stimulusIndex0][trial.stimulusIndex1],
			  fractions[kSecondInterval], 
			  stimulusTotals[kSecondInterval][trial.stimulusIndex0][trial.stimulusIndex1],
			  pFirst, 1.0 - pFirst, trial.stimulusInterval); */
	}
	 
// update the fixtation and response windows

    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSPPFixWindowWidthDegKey]];
	[respWindows[kFirstInterval] setAzimuthDeg:[[task defaults] floatForKey:MSPPRespWindow0AziKey]];
	[respWindows[kFirstInterval] setElevationDeg:[[task defaults] floatForKey:MSPPRespWindow0EleKey]];
	[respWindows[kSecondInterval] setAzimuthDeg:[[task defaults] floatForKey:MSPPRespWindow1AziKey]];
	[respWindows[kSecondInterval] setElevationDeg:[[task defaults] floatForKey:MSPPRespWindow1EleKey]];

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
