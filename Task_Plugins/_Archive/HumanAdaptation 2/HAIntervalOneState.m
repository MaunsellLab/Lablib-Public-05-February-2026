//
//  HAIntervalOneState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

//////////
////////
// Change the name to stimuli
///////

#import "HAIntervalOneState.h" 
#import "UtilityFunctions.h"

@implementation HAIntervalOneState

- (void)stateAction {

	int time, intervalMS, targetMS;
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	double letterRateHz;
	
	letterRateHz = [[task defaults] floatForKey: HAStimulationHzKey];
	targetMS = 1000 * trial.targetCount / letterRateHz;
	intervalMS = targetMS + [[task defaults] integerForKey:HARespTimeMSKey];
	
	expireTime = [LLSystemUtil timeFromNow:targetMS]; 
	
	intervalStop = NO;
	[stimuli getStimDuration:intervalMS type: trial.stimulusType];
	[[task dataDoc] putEvent:@"stimMS" withData:&intervalMS];

	if ([[task defaults] boolForKey:HADoSoundsKey]) {
		for (time = 0; time < 4; time ++) {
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

    return @"IntervalOne";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:HAFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else if ([stimuli responseButtonDown])  {
		eotCode = kEOTWrong;
		intervalStop = YES;
		return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	else if ([stimuli targetPresented]) {
		return [[task stateSystem] stateNamed:@"Posttarget"];
	}
    return nil;
}

@end
