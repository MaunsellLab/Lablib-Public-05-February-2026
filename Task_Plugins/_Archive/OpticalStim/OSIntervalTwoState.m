//
//  OSIntervalTwoState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OSIntervalTwoState.h"
#import "UtilityFunctions.h"

@implementation OSIntervalTwoState

- (void)stateAction;
{
	long time;
	float normalizedValue, stimulusValue;
	PulseTrainData *pTrain;
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	long intervalMS = [[task defaults] integerForKey:OSIntervalMSKey];

	stimulusValue = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue : 0;
	switch (trial.stimulusType) {
		case kElectricalStimulus:
			pTrain = currentTrainParameters(stimulusValue);
			[stimTrainDevice setTrainParameters:pTrain];
			[stimTrainDevice stimulate];
			expireTime = [LLSystemUtil timeFromNow:intervalMS];
			normalizedValue = stimulusValue / [[task defaults] floatForKey:OSMaxCurrentKey];
			break;
		case kOpticalStimulus:
			pTrain = opticalTrainParameters(stimulusValue);
			if (pTrain->amplitude == -FLT_MAX) {						// Invalid amplitude request -- stop running
				[task setMode:kTaskIdle];
				return;	
			}
			[stimTrainDevice setTrainParameters:pTrain];
			[stimTrainDevice stimulate];
			expireTime = [LLSystemUtil timeFromNow:intervalMS];
			normalizedValue = stimulusValue / [[task defaults] floatForKey:OSMaxLevelMWKey];
			break;
		case kVisualStimulus:
		default:
			[stimuli runContrast:stimulusValue duration:intervalMS interval:(trial.stimulusInterval == kSecondInterval)];
			normalizedValue = stimulusValue / 
			[[task defaults] floatForKey:OSMaxContrastKey];
	}
	[[task dataDoc] putEvent:@"intervalTwo" withData:&stimulusValue];	
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	if ([[task defaults] boolForKey:OSDoSoundsKey]) {
		for (time = 0; time < 4; time++) {
			if (intervalMS <= 150 + 100 * time) {
				[sounds[time] play];
				break;
			}
		}
		if (time > 3) {
			[sounds[time] play];
		}
	}
}

- (NSString *)name {

    return @"IntervalTwo";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:OSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		brokeDuringStim = (trial.stimulusInterval == kSecondInterval);
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (((trial.stimulusType != kVisualStimulus) 
				&& [LLSystemUtil timeIsPast:expireTime] && [stimTrainDevice samplesReady]) || 
				(trial.stimulusType == kVisualStimulus && ![stimuli stimulusOn])) {
		return [[task stateSystem] stateNamed:@"Poststim"];
	}
    return nil;
}


@end
