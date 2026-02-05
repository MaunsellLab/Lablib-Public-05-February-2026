//
//  CUStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUStarttrialState.h"
#import "CUUtilityFunctions.h"
#import "CUDigitalOut.h"

@implementation CUStarttrialState

- (void)stateAction;
{
	long lValue;
	LLGabor *gabors[kLocations];
	FixWindowData fixWindowData, respWindowData, wrongWindowData;
    static long trialCount = 0;
	
	eotCode = keyboardDetect = -1;
    trialEndTimeS = 0;

// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
    [eyeLinkXYController nextCalibrationPosition:fixWindowData.index];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation

// fixWindow is not being updated

	fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CUFixWindowWidthDegKey]];

	gabors[kLoc0] = [stimuli gabor0];
	gabors[kLoc1] = [stimuli gabor1];
	[respWindow setAzimuthDeg:[gabors[trial.correctLoc] azimuthDeg] elevationDeg:[gabors[trial.correctLoc] elevationDeg]];
	[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CURespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindow rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:respWindowData.windowDeg];
	[wrongWindow setAzimuthDeg:[gabors[1 - trial.correctLoc] azimuthDeg] elevationDeg:[gabors[1 - trial.correctLoc] elevationDeg]];
	[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CURespWindowWidthDegKey]];
	wrongWindowData.index = 0;
	wrongWindowData.windowDeg = [wrongWindow rectDeg];
	wrongWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:wrongWindowData.windowDeg];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];		// flush data buffers
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.targetIndex];
	[digitalOut outputEvent:kTrialStartCode withData:trialCount++];
	
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];	// for now, it has no practical functions
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
	
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeLeftCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kLeftEye]];
	[[task dataDoc] putEvent:@"eyeRightCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kRightEye]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
	[[task dataDoc] putEvent:@"wrongWindow" withData:&wrongWindowData];
}

- (NSString *)name {

    return @"CUStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:CUFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"CUBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"CUFixon"];
	} 
}

@end
