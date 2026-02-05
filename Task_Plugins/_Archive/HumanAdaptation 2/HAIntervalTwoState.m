//
//  HAIntervalTwoState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

// This state has been skipped in this plugIn

#import "HAIntervalTwoState.h"
#import "UtilityFunctions.h"

@implementation HAIntervalTwoState

- (void)stateAction;
{
	long time;
	float normalizedValue, stimulusValue;
	StimTrainData *pTrain;
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	long intervalMS = [[task defaults] integerForKey:HAIntervalMSKey];

	stimulusValue = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue : 0;
	switch (trial.stimulusType) {
	case kElectricalStimulus:
		pTrain = stimTrainParameters(stimulusValue);
		[stimTrainDevice setTrainParameters:pTrain];
		[stimTrainDevice stimulate];
		expireTime = [LLSystemUtil timeFromNow:intervalMS];
		normalizedValue = stimulusValue / 
						[[task defaults] floatForKey:HAMaxCurrentKey];
		break;
	case kVisualStimulus:
	default:
		//[stimuli runContrast:stimulusValue duration:intervalMS];
		normalizedValue = stimulusValue / 
						[[task defaults] floatForKey:HAMaxContrastKey];
	}
	[[task dataDoc] putEvent:@"intervalTwo" withData:&stimulusValue];	
#ifdef kUseLLDataDevices
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
#else
    [[task synthDataSource] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
#endif
	if ([[task defaults] boolForKey:HADoSoundsKey]) {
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
		return stateSystem->endtrial;
	}
	if ([[task defaults] boolForKey:HAFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		stateSystem->brokeDuringStim = (trial.stimulusInterval == kSecondInterval);
		return stateSystem->endtrial;
	}
	/*if (((trial.stimulusType == kElectricalStimulus) && [LLSystemUtil timeIsPast:expireTime]) || 
						(trial.stimulusType == kVisualStimulus && ![stimuli stimulusOn])) {
		return stateSystem->poststim;
	}*/
    return nil;
}


@end
