//
//  MRStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRStarttrialState.h"
#import "UtilityFunctions.h"
#import "MRDigitalOut.h"

@implementation MRStarttrialState

- (void)stateAction;
{
	long lValue;
	LLGabor *gabors[kLocations];
	FixWindowData fixWindowData;
	
	eotCode = -1;
	
// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation

// fixWindow is not being updated

	fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MRFixWindowWidthDegKey]];

	gabors[kAttend0] = [stimuli gabor0];
	gabors[kAttend1] = [stimuli gabor1];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];		// flush data buffers
	[[task collectorTimer] fire];
	lValue = [trialBlock currentTrialIndex];
	[[task dataDoc] putEvent:@"trialStart" withData:&lValue];
	[stimTrainDevice outputEvent:0x0090 withData:0x0091];
	
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];	// for now, it has no practical functions
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
 	
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
}

- (NSString *)name {

    return @"MRStarttrial";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:MRFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"MRBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"MRFixon"];
	} 
}

@end
