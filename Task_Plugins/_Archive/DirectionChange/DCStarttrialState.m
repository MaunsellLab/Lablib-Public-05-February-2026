//
//  DCStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCStarttrialState.h"
#import "UtilityFunctions.h"

@implementation DCStarttrialState

- (void)stateAction {

//	long lValue, index;
	long lValue;
	NSPoint aziEle;
//	FixWindowData fixWindowData, respWindowData[kLocations];
	FixWindowData fixWindowData, respWindowData;
	
//	NSPoint	tmp;

	eotCode = -1;
	
// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation

// fixWindow is not being updated
//	aziEle = [[task eyeCalibrator] calibrationOffsetPointDeg];
//	[fixWindow setAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
//	NSLog(@"test: %f, %f", aziEle.x, aziEle.y);

	fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:DCFixWindowWidthDegKey]];

	aziEle = azimuthAndElevationForStim();
	[respWindows setAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
	[respWindows setWidthAndHeightDeg:[[task defaults] floatForKey:DCRespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindows rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:respWindowData.windowDeg];

//	tmp = [[task eyeCalibrator] calibrationOffsetPointDeg];
//	NSLog(@"test: %f, %f", fixWindowData.windowDeg.origin.x, fixWindowData.windowDeg.origin.y);

//	for (index = 0; index < kLocations; index++) {
//		aziEle = azimuthAndElevationForStim();
//		[respWindows[index] setAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
//		[respWindows[index] setWidthAndHeightDeg:[[task defaults] floatForKey:DCRespWindowWidthDegKey]];
//		respWindowData[index].index = index;
//		respWindowData[index].windowDeg = [respWindows[index] rectDeg];
//		respWindowData[index].windowUnits = [[task eyeCalibrator] 
//				unitRectFromDegRect:respWindowData[index].windowDeg];
//	}

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];		// flush data buffers
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.targetIndex];
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];	// for now, it has no practical functions
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
	
// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
//	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[0]];
//	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData[1]];
}

- (NSString *)name {

    return @"DCStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:DCFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"DCBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"DCFixon"];
	} 
}

@end
