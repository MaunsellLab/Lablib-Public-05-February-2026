//
//  MSSIntertrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSIntertrialState.h"
#import "UtilityFunctions.h"

@implementation MSSIntertrialState

- (void)stateAction;
{
	float maxStim, minStim, jitterFraction;
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSSIntertrialMSKey]];
	eotCode = kEOTCorrect;							// Default eot code is correct
	brokeDuringStim = NO;							// flag for fixation break during stimulus presentation	
	[stimuli erase];								// clear any blanked screen
	[stimuli makeNewBackground];					// make a new texture

// Check whether there are trials remaining to be done

	if (q->qConds[kQUESTCondition]->trialsTotal >= [[task defaults] integerForKey:MSSTrialLimitKey]) {
		[task setMode:kTaskIdle];
		return;
	}

	trial.stimulusType = [[task defaults] integerForKey:MSSStimTypeKey];
	maxStim = (trial.stimulusType == kVisualStimulus) ? [[task defaults] floatForKey:MSSMaxContrastKey] :
				[[task defaults] floatForKey:MSSMaxCurrentKey];
	minStim = (trial.stimulusType == kVisualStimulus) ? [[task defaults] floatForKey:MSSMinContrastKey] :
				[[task defaults] floatForKey:MSSMinCurrentKey];
//	trial.stimulusValue = valueFromIndex(trial.stimulusIndex, getStimParams(trial.stimulusType));
//	stimulusValueLog10 = QuestQuantile(q, kQUESTCondition);			// get the intensity to test on this trial (int rounded)
//	trial.stimulusValue = lround(exp(stimulusValueLog10 * log(10.0)));		// get the intensity to test on this trial (int rounded)
//	trial.stimulusValue = MIN(50, MAX(1, trial.stimulusValue));		 // limits should be from dialog
//	trial.stimulusValue = lround(QuestQuantile(q, kQUESTCondition)); // get the intensity to test on this trial (int rounded)
	trial.stimulusValue = QuestQuantile(q, kQUESTCondition); // get the intensity to test on this trial (int rounded)
	jitterFraction = [[task defaults] integerForKey:MSSTestJitterPCKey] / 100.0;
	NSLog(@"%f requested, max %f min %f", trial.stimulusValue, maxStim, minStim);
	trial.stimulusValue += trial.stimulusValue * ((rand() % 20000) - 10000.0) / 10000.0 * jitterFraction;				
	trial.stimulusValue = MIN(maxStim, MAX(minStim, trial.stimulusValue));
	trial.stimulusIndex = 0;
	trial.stimulusInterval = rand() % 2;
	
	// update the fixtation and response windows

    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSSFixWindowWidthDegKey]];
	[respWindows[kFirst] setAzimuthDeg:[[task defaults] floatForKey:MSSRespWindow0AziKey]];
	[respWindows[kFirst] setElevationDeg:[[task defaults] floatForKey:MSSRespWindow0EleKey]];
	[respWindows[kSecond] setAzimuthDeg:[[task defaults] floatForKey:MSSRespWindow1AziKey]];
	[respWindows[kSecond] setElevationDeg:[[task defaults] floatForKey:MSSRespWindow1EleKey]];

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
    else if ([LLSystemUtil timeIsPast:expireTime] && [stimuli backgroundReady]) {
        return [[task stateSystem] stateNamed:@"Starttrial"];
    }
    return nil;
}

@end
