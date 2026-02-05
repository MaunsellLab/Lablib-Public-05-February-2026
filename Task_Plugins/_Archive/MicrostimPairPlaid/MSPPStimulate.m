/*
 *  MSPPStimulate.m
 *  MicrostimPairPlaid
 *
 *  Created by maunsell on 7/9/10.
 *  Copyright 2010 Harvard Medical School. All rights reserved.
 *
 */

#import "MSPPStimulate.h"
#import "UtilityFunctions.h"

@implementation MSPPStimulate

- (void)stateAction;
{	
	long preIntervalMS = [[task defaults] integerForKey:MSPPPreintervalMSKey];

	if ([[task defaults] boolForKey:MSPPFixateKey]) {				// fixation required && fixated
		[[task dataDoc] putEvent:@"fixate"];
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
					delayMS:preIntervalMS * 0.8];
		if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	[stimuli runStimuli];
}

- (NSString *)name {
	
    return @"Stimulate";
}

- (LLState *)nextState {
	
	if ([task mode] == kTaskIdle) {
		[stimuli abort];
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MSPPFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
		[stimuli abort];
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"TargetsOn"];
	}
    return nil;
}

- (void)updateCalibration {
	
	if ([fixWindow inWindowDeg:[task currentEyeDeg]]) {
		[[task eyeCalibrator] updateCalibration:[task currentEyeDeg]];
	}
}


@end
