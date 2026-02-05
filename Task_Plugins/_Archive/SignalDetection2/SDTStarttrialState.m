//
//  SDTStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTStarttrialState.h"
#import "SDTDigitalOut.h"
#import "SDTUtilities.h"

@implementation SDTStarttrialState

- (void)stateAction;
{
	long lValue, respLoc, wrongLoc;
	LLGabor *gabors[kLocations];
	FixWindowData fixWindowData, respWindowData;
	
	eotCode = keyCode = -1;
    trialCounter++;
	
// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation

// fixWindow is not being updated

	fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDTFixWindowWidthDegKey]];

	gabors[kAttend0] = [stimuli gabor0];
	gabors[kAttend1] = [stimuli gabor1];
	respLoc = (trial.validTrial) ? trial.attendLoc : 1 - attendLoc;
	wrongLoc = (trial.validTrial) ? 1 - attendLoc : trial.attendLoc;
	[respWindow setAzimuthDeg:[gabors[respLoc] azimuthDeg] elevationDeg:[gabors[respLoc] elevationDeg]];
	[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDTRespWindowWidthDegKey]];
	respWindowData.index = 0;
	respWindowData.windowDeg = [respWindow rectDeg];
	respWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:respWindowData.windowDeg];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];
	[[task dataController] readDataFromDevices];		// flush data buffers
	[[task collectorTimer] fire];
	[[task dataDoc] putEvent:@"trialStart" withData:&trialCounter];
	[digitalOut outputEvent:kTrialStartDigitOutCode withData:trialCounter];
	
	[[task dataDoc] putEvent:@"trial" withData:&trial];
	lValue = 0;
	[[task dataDoc] putEvent:@"sampleZero" withData:&lValue];	// for now, it has no practical functions
	[[task dataDoc] putEvent:@"spikeZero" withData:&lValue];
	
// Restart data collection immediately after declaring the zerotimes
    
    //LLEyeCalibrationData *cal = [[task eyeCalibrator] calibrationDataForEye:kLeftEye];
    
    //NSLog(@"m11: %f", cal->calibration.m11);
    
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	[[task dataDoc] putEvent:@"eyeLeftCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kLeftEye]];
	[[task dataDoc] putEvent:@"eyeRightCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kRightEye]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
	[[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
}

- (NSString *)name {

    return @"SDTStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDTFixateKey] && [SDTUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"SDTBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"SDTFixon"];
	} 
}

@end
