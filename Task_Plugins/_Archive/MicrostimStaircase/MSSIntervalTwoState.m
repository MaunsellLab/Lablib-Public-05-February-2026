//
//  MSSIntervalTwoState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSIntervalTwoState.h"
#import "UtilityFunctions.h"

@implementation MSSIntervalTwoState

- (void)stateAction;
{
	long time;
	float normalizedValue, stimulusValue;
	StimTrainData *pTrain;
    NSSound *theSound;
    NSString *soundNames[] = {k200Hz100msSq, k200Hz200msSq, k200Hz300msSq, k200Hz400msSq, k200Hz500msSq};

	long intervalMS = [[task defaults] integerForKey:MSSIntervalMSKey];

	stimulusValue = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue : 0;
	NSLog(@"Interval 2 stimulusValue %f", stimulusValue);
	switch (trial.stimulusType) {
	case kElectricalStimulus:
		pTrain = stimTrainParameters(stimulusValue);
		[stimTrainDevice setTrainParameters:pTrain];
		[stimTrainDevice stimulate];
		expireTime = [LLSystemUtil timeFromNow:intervalMS];
		normalizedValue = stimulusValue / 
						[[task defaults] floatForKey:MSSMaxCurrentKey];
		break;
	case kVisualStimulus:
	default:
		[stimuli runContrast:stimulusValue duration:intervalMS];
		normalizedValue = stimulusValue / 
						[[task defaults] floatForKey:MSSMaxContrastKey];
	}
	[[task dataDoc] putEvent:@"intervalTwo" withData:&stimulusValue];	
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	if ([[task defaults] boolForKey:MSSDoSoundsKey]) {
		for (time = 0; time < 4; time++) {
			if (intervalMS <= 150 + 100 * time) {
                theSound = [NSSound soundNamed:soundNames[time]];
                [[NSSound soundNamed:soundNames[time]] play];
				break;
			}
		}
		if (time > 3) {
            theSound = [NSSound soundNamed:soundNames[time]];
            [[NSSound soundNamed:soundNames[time]] play];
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
	if ([[task defaults] boolForKey:MSSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		brokeDuringStim = (trial.stimulusInterval == kSecondInterval);
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (((trial.stimulusType == kElectricalStimulus) && [LLSystemUtil timeIsPast:expireTime]) || 
						(trial.stimulusType == kVisualStimulus && ![stimuli stimulusOn])) {
		return [[task stateSystem] stateNamed:@"Poststim"];
	}
    return nil;
}


@end
