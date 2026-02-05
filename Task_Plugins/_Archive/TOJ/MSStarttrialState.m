//
//  MSStarttrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSStarttrialState.h"

@implementation MSStarttrialState

- (void)stateAction {

	long lValue, interval ;
	FixWindowData fixWindowData, respWindowData[kIntervals];
	fixated=NO;
	hadLeverDown=NO;
    leverisDownFlag=NO; //at the very beginning of the trial, put the flag for putEvent leverIsDown to NO
	eraseFP=NO;
	ignoresLever=NO;


// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
	for (interval = kFirst; interval < kIntervals; interval++) {
		[respWindows[interval] setWidthAndHeightDeg:[[task defaults] floatForKey:MSRespWindowWidthDegKey]];
		respWindowData[interval].index = interval;
		respWindowData[interval].windowDeg = [respWindows[interval] rectDeg];
		respWindowData[interval].windowUnits = [[task eyeCalibrator] 
				unitRectFromDegRect:respWindowData[interval].windowDeg];
	}

// Initialize the stimuli for this trial

	//[stimuli configureStimuli]; //sma removed as the same is used for initialzing the stimulus for this trial in MSIntertrialState.m
	
// Stop data collection before this block of events

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.stimulusIndex];
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	[[task dataDoc] putEvent:@"parameters" withData:&myParameters];
	 
	
	// sma added on 17 Feb 09
	//[[task dataDoc] putEvent:@"parameters" withData:&myParameters];
	//[[task dataDoc] putEvent:@"stimParams" withData:&stimParams];
	//[[task dataDoc] putEvent:@"SOADesc" withData:&myParameters];
	[[task dataDoc] putEvent:@"blockDesc" withData:&blockDesc];
	[[task dataDoc] putEvent:@"stimDesc" withData:&stimDesc];

	//lValue = kSamplePeriodMS;
	lValue=0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];
	//lValue = kTimestampTickMS;
	lValue=0;
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];

	// smaJHRM anything lever specific???
	
   
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	//[[task dataDoc] putEvent:@"leverIsUp"]; 	//sma: redundant
	//[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[kFirst]]; //sma:not used in my code
	//[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[kSecond]]; //sma:not used in my code
}

- (NSString *)name {

    return @"Starttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  && touchingLever && (leverisDownFlag==NO ))  { 
		[[task dataDoc] putEvent:@"leverIsDown"]; 
		leverisDownFlag=YES;
	}
	if ([[task defaults] boolForKey:MSFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"Blocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"Fixon"];
	} 
}

@end
