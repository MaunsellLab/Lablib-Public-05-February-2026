//
//  HAPrestimState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAPrestimState.h"

@implementation HAPrestimState

- (void)stateAction {

	long preIntervalMS = [[task defaults] integerForKey:HAPreintervalMSKey];
	
	//[stimuli setFixSpot:NO];
	[stimuli erase];
	if ([[task defaults] boolForKey:HAFixateKey] || [[task defaults] boolForKey:HALeverKey]) {				
		if ([[task defaults] boolForKey:HAFixateKey]) {		// fixation required && fixated
			[[task dataDoc] putEvent:@"fixate"];
		}
		if ([[task defaults] boolForKey:HALeverKey]) {
			[[task dataDoc] putEvent:@"leverDown"];
		}
		//[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
		//		delayMS:preIntervalMS * 0.8];
		if ([[task defaults] boolForKey:HADoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	[[task dataDoc] putEvent:@"preStimTime"];
	expireTime = [LLSystemUtil timeFromNow:preIntervalMS];
}

- (NSString *)name {

    return @"Prestim";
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
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IntervalOne"];
	}
	return nil;
}

@end
