//
// ARFStarttrialState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFStarttrialState.h"
#import "ARFUtilities.h"
#import "ARFDigitalOut.h"

@implementation ARFStarttrialState

- (void)stateAction {

	long longValue;
	FixWindowData fixWindowData;
    eotCode = keyCode = -1;
    trialCounter++;

    // Prepare structures describing the fixation and response windows
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] calibrationOffsetPointDeg]];			// keep synth data on offset fixation
    
    // fixWindow is not being updated
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
	
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
	[[task dataController] readDataFromDevices]; // flush data buffers
	[[task collectorTimer] fire];
	
    [[task dataDoc] putEvent:@"trialStart" withData:&trialCounter];
    //[digitalOut outputEvent:kARFMapDigitOutCode withData:kARFMapDigitOutCode+1];
    //[digitalOut outputEvent:kTrialStartDigitOutCode withData:trialCounter];
    [stimTrainDevice outputDigitalEvent:kARFMapDigitOutCode withData:(kARFMapDigitOutCode+1)];
    [stimTrainDevice outputDigitalEvent:kTrialStartDigitOutCode withData:trialCounter];
    
    //[[task dataDoc] putEvent:@"trial" withData:&trial];
	longValue = kSamplePeriodMS;
	[[task dataDoc] putEvent:@"sampleZero" withData:&longValue];
	longValue = kTimestampTickMS;
	[[task dataDoc] putEvent:@"spikeZero" withData:&longValue];
    
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableData];
	[[task dataDoc] putEvent:@"eyeLeftCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kLeftEye]];
	[[task dataDoc] putEvent:@"eyeRightCalibration" withData:[[task eyeCalibrator] calibrationDataForEye:kRightEye]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
    
    
    NSLog(@"State: ARFStarttrial");
    NSLog(@"Require Fixation= %hhd",[[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey]);
    NSLog(@"fixWindow= %hhd",[ARFUtilities inWindow:fixWindow]);
}

- (NSString *)name {

    return @"ARFStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"ARFEndtrial"];
	}
	if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && [ARFUtilities inWindow:fixWindow]) {
    //if ([[task defaults] boolForKey:ARFDoFixateKey] && [ARFUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"ARFBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"ARFFixon"];
	} 
}

@end
