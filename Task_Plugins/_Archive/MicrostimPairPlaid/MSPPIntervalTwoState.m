//
//  MSPPIntervalTwoState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPIntervalTwoState.h"
#import "UtilityFunctions.h"

@implementation MSPPIntervalTwoState

- (void)stateAction;
{
	long time;
	float normalizedValue, stimulusValue0, stimulusValue1;
	PulseTrainData *pTrain;
	NSMutableArray *trainArray;
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	long intervalMS = [[task defaults] integerForKey:MSPPIntervalMSKey];

	stimulusValue0 = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue0 : 0;
	stimulusValue1 = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue1 : 0;
	switch (trial.stimulusType) {
		case kElectricalStimulus:
			trainArray = [[[NSMutableArray alloc] init] autorelease];
			pTrain = stimTrainParameters(0, stimulusValue0);
			[trainArray addObject:[NSValue valueWithBytes:pTrain objCType:@encode(PulseTrainData)]];
			pTrain = stimTrainParameters(1, stimulusValue1);
			[trainArray addObject:[NSValue valueWithBytes:pTrain objCType:@encode(PulseTrainData)]];
			[stimTrainDevice setTrainArray:trainArray];
			[stimTrainDevice stimulate];
			expireTime = [LLSystemUtil timeFromNow:intervalMS];
			normalizedValue = MAX(stimulusValue0, stimulusValue1) / 
			[[task defaults] floatForKey:MSPP0MaxCurrentKey];
			break;
		case kVisualStimulus:
		default:
			[stimuli runContrast0:stimulusValue0 contrast1:stimulusValue1 duration:intervalMS 
						 interval:(trial.stimulusInterval == kSecondInterval)];
			normalizedValue = MAX(stimulusValue0, stimulusValue1) / 
			[[task defaults] floatForKey:MSPP0MaxContrastKey];
	}
	[[task dataDoc] putEvent:@"intervalTwo" withData:&stimulusValue0];  // Need to fix for two values	
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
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
	if ([[task defaults] boolForKey:MSPPFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		brokeDuringStim = (trial.stimulusInterval == kSecondInterval);
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (((trial.stimulusType == kElectricalStimulus) && [LLSystemUtil timeIsPast:expireTime] &&
						[stimTrainDevice samplesReady]) || 
						(trial.stimulusType == kVisualStimulus && ![stimuli stimulusOn])) {
		return [[task stateSystem] stateNamed:@"Poststim"];
	}
    return nil;
}


@end
