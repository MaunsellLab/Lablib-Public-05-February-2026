//
//  MSPStarttrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPStarttrialState.h"

@implementation MSPStarttrialState

- (void)stateAction {

	long lValue, interval;
	FixWindowData fixWindowData, respWindowData[kIntervals];

// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
	for (interval = kFirstInterval; interval < kIntervals; interval++) {
		[respWindows[interval] setWidthAndHeightDeg:[[task defaults] floatForKey:MSPRespWindowWidthDegKey]];
		respWindowData[interval].index = interval;
		respWindowData[interval].windowDeg = [respWindows[interval] rectDeg];
		respWindowData[interval].windowUnits = [[task eyeCalibrator] 
				unitRectFromDegRect:respWindowData[interval].windowDeg];
	}

// Stop data collection before this block of events

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.stimulusIndex];
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = kSamplePeriodMS;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];
	lValue = kTimestampTickMS;
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];

// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[kFirstInterval]];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[kSecondInterval]];
}

- (NSString *)name {

    return @"Starttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MSPFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"Blocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"Fixon"];
	} 
}

@end
