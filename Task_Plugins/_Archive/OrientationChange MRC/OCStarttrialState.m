//
//  OCStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStarttrialState.h"
#import "UtilityFunctions.h"
#import "OCUtilities.h"
#import "OCDigitalOut.h"

@implementation OCStarttrialState

- (void)stateAction;
{
	long lValue, respLoc, wrongLoc;
	LLGabor *gabors[kLocations];
	FixWindowData fixWindowData, respWindowData, wrongWindowData;
	
	eotCode = -1;
	
// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation

// fixWindow is not being updated

	fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCFixWindowWidthDegKey]];

	gabors[kAttend0] = [stimuli gabor0];
	gabors[kAttend1] = [stimuli gabor1];
	respLoc = (trial.validTrial) ? trial.attendLoc : 1 - attendLoc;
	wrongLoc = (trial.validTrial) ? 1 - attendLoc : trial.attendLoc;
	[respWindow setAzimuthDeg:[gabors[respLoc] azimuthDeg] elevationDeg:[gabors[respLoc] elevationDeg]];
	[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindow rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:respWindowData.windowDeg];
	[wrongWindow setAzimuthDeg:[gabors[wrongLoc] azimuthDeg] elevationDeg:[gabors[wrongLoc] elevationDeg]];
	[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
	wrongWindowData.index = 0;
	wrongWindowData.windowDeg = [wrongWindow rectDeg];
	wrongWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:wrongWindowData.windowDeg];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];		// flush data buffers
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.targetIndex];
	[digitalOut outputEvent:0x0090 withData:0x0091];
	
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];	// for now, it has no practical functions
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
	
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeLeftCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kLeftEye]];
	[[task dataDoc] putEvent:@"eyeRightCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kRightEye]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
	[[task dataDoc] putEvent:@"wrongWindow" withData:&wrongWindowData];
}

- (NSString *)name {

    return @"OCStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:OCFixateKey] && [OCUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"OCBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"OCFixon"];
	} 
}

@end
