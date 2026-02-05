//
//  OCStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStarttrialState.h"
#import "UtilityFunctions.h"
#import "OCDigitalOut.h"

@implementation OCStarttrialState

- (void)stateAction;
{
	long lValue, respLoc;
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
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCFixWindowWidthDegKey]];

	gabors[kAttend0] = [stimuli gabor0];
	gabors[kAttend1] = [stimuli gabor1];
	respLoc = (trial.validTrial) ? trial.attendLoc : 1 - trial.attendLoc;
	[respWindow setAzimuthDeg:[gabors[respLoc] azimuthDeg] elevationDeg:[gabors[respLoc] elevationDeg]];
	[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindow rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:respWindowData.windowDeg];
	[wrongWindow setAzimuthDeg:[gabors[1 - respLoc] azimuthDeg] elevationDeg:[gabors[1 - respLoc] elevationDeg]];
	[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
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
    
    NSLog(@"targetOnTimeMS %ld", trial.targetOnTimeMS);
}

- (NSString *)name {

    return @"OCStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:OCFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"OCBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"OCFixon"];
	} 
}

@end
