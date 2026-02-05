//
//  MTFStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFStarttrialState.h"
#import "UtilityFunctions.h"

@implementation MTFStarttrialState

- (void)stateAction {

	long lValue, index;
	NSPoint aziEle;
	FixWindowData fixWindowData, respWindowData;

// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTFFixWindowWidthDegKey]];
	aziEle = azimuthAndElevationForStimIndex(index);
	[respWindow setAzimuthDeg:-aziEle.x elevationDeg:-aziEle.y];
	[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTFRespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindow rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator]  unitRectFromDegRect:respWindowData.windowDeg];

// Stop data collection before this block of events

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];
    [[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trial.targetIndex];
	[digitalOut outputEvent:kPlexonTrialStart withData:0xFFFF]; 
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];

// Restart data collection immediately after declaring the zerotimes

    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
	lValue = [[task defaults] integerForKey:MTFExpTypeKey];
	[[task dataDoc] putEvent:@"expType" withData:&lValue];
	
}

- (NSString *)name {

    return @"MTFStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return  [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTFFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"MTFBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"MTFFixon"];
	} 
}

@end
