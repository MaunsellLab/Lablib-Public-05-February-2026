//
//  SRFMStarttrialState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMStarttrialState.h"

@implementation SRFMStarttrialState

- (void)stateAction {

	long longValue;
	FixWindowData fixWindowData;

// Prepare structures describing the fixation and response windows;
	
	fixWindowData.index = [[task eyeCalibrator] nextCalibrationPosition];
	[[task synthDataDevice] setOffsetDeg:[[task eyeCalibrator] offsetDeg]];			// keep synth data on offset fixation
    fixWindowData.windowDeg = [fixWindow rectDeg];
    fixWindowData.windowUnits = [[task eyeCalibrator] unitRectFromDegRect:fixWindowData.windowDeg];
	
	[[task dataController] setDataEnabled:[NSNumber numberWithBool:NO]];							// Stop/start to reset data timers
    [[task dataController] setDataEnabled:[NSNumber numberWithBool:YES]];
	longValue = 0;
	[[task dataDoc] putEvent:@"trialStart" withData:&longValue];
	[digitalOut outputEvent:kPlexonTrialStart withData:0xFFFF]; 
	//[[task dataDoc] putEvent:@"trial" withData:&trial];
	longValue = kSamplePeriodMS;
	[[task dataDoc] putEvent:@"sampleZero" withData:&longValue];
	longValue = kTimestampTickMS;
	[[task dataDoc] putEvent:@"spikeZero" withData:&longValue];
	[[task dataDoc] putEvent:@"eyeCalibration" withData:[[task eyeCalibrator] calibrationData]];
	[[task dataDoc] putEvent:@"eyeWindow" withData:&fixWindowData];
}

- (NSString *)name {

    return @"SRFMStarttrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return  [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey] && 
			[fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"SRFMBlocked"];
	}
	else {
		return [[task stateSystem] stateNamed:@"SRFMFixon"];
	} 
}

@end
