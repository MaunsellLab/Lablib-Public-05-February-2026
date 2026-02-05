//
//  HAStarttrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAStarttrialState.h"

@implementation HAStarttrialState

- (void)stateAction {

//	long lValue;
//	FixWindowData fixWindowData;

// Prepare structures describing the fixation and response windows;
/*	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
*/
// Stop data collection before this block of events

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];				// Drain remaining data from buffers
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.targetCount];
	[digitalOut outputEvent:kDigitOutTrialStartEvent withData:kDigitOutTrialStartData];
	[[task dataDoc] putEvent:@"trial" withData:&trial];
/*	
	lValue = kSamplePeriodMS;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];
	lValue = kTimestampTickMS;
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
*/
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
//	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	
	fixated = hadLeverDown = NO;
	[stimuli responseButtonDown];			// Clear any responses
}

- (NSString *)name {

    return @"Starttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:HAFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"Blocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"Fixon"];
	} 
}

@end
