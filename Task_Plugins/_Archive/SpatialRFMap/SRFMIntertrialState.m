//
//  SRFMIntertrialState.m
//  Spatial Receptive Map Task
//
//  Created by Joonyeol Lee on Mon July 18 2005.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMIntertrialState.h"

@implementation SRFMIntertrialState

- (void)stateAction {
	long	fixationTimeMS, trialDurMS, stimNum, i, *stimulusState;
	float	fixationJitter;
	double	*spatialAzi, *spatialEle, *spatialDir, *spatialSpeed, *spatialSFreq, *spatialTFreq;
	
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:SRFMIntertrialMSKey]];
	eotCode = kEOTCorrect;			// Default eot code is correct
	
// update the fixtation and response windows

    [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:SRFMFixWindowWidthDegKey]];
	
// set the trial duration
	fixationTimeMS = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMFixateMSKey];
	fixationJitter = [[NSUserDefaults standardUserDefaults] floatForKey:SRFMFixateJitterPCKey]/100.00;
	trialDurMS = rand()%(long)(2*(float)fixationTimeMS*fixationJitter) + (long)((float)fixationTimeMS * (1.00 - fixationJitter));
	
	stateSystem->trial.trialDurMS = trialDurMS;
	
	trialDurMS = trialDurMS - [[NSUserDefaults standardUserDefaults] integerForKey:SRFMPreIntervalMSKey];
	
// set the number of stimuliSRFM per each trial
	stimNum = round((float)trialDurMS/([[NSUserDefaults standardUserDefaults] floatForKey:SRFMStimDurMSKey] +
		[[NSUserDefaults standardUserDefaults] floatForKey:SRFMInterIntervalMSKey]));
	stateSystem->stimdesc.stimNum = stimNum;
	stateSystem->stimdesc.stimIndex = 0;

// get the stimulus list
	[stimlistcontrol getStimSpatial:stimNum];
	spatialAzi = [stimlistcontrol getSpatialAzi];
	spatialEle = [stimlistcontrol getSpatialEle];
	spatialDir = [stimlistcontrol getSpatialDir];
	spatialSpeed = [stimlistcontrol getSpatialSpeed];
	spatialSFreq = [stimlistcontrol getSpatialSFreq];
	spatialTFreq = [stimlistcontrol getSpatialTFreq];
	stimulusState = [stimlistcontrol getStimState];
	
	for (i = 0; i<kMaxLength; i++){
		stateSystem->stimdesc.stimAziDeg[i] = *(spatialAzi+i);
		stateSystem->stimdesc.stimEleDeg[i] = *(spatialEle+i);
		stateSystem->stimdesc.stimDir[i] = *(spatialDir+i);
		stateSystem->stimdesc.stimSpeed[i] = *(spatialSpeed + i);
		stateSystem->stimdesc.stimSFreq[i] = *(spatialSFreq+i);
		stateSystem->stimdesc.stimTFreq[i] = *(spatialTFreq+i);
		stateSystem->stimdesc.stimState[i] = *(stimulusState+i);
	}
	
}

- (NSString *)name;
{
    return @"SRFMIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskStopping) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"SRFMStarttrial"];
    }
    return nil;
}

@end
