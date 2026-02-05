//
//  SRFMFixateState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMPreStimState.h"

@implementation SRFMPreStimState

- (void)stateAction {

	long preIntervalMS = [[NSUserDefaults standardUserDefaults] integerForKey:SRFMPreIntervalMSKey];
	
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey]) {				// fixation required && fixated
		[[task dataDoc] putEvent:@"prestim"];
		[digitalOut outputEvent:kPlexonFixate withData:0xffff]; 
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:Nil
				delayMS:stateSystem->trial.trialDurMS * 0.8];
		if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	expireTime = [LLSystemUtil timeFromNow:preIntervalMS];
}

- (NSString *)name {

    return @"SRFMPreStim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey] && 
						![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"SRFMVisualStim"];
	}
	return nil;
}

- (void)updateCalibration {

	if ([fixWindow inWindowDeg:[task currentEyeDeg]]) {
		[[task eyeCalibrator] updateCalibration:[task currentEyeDeg]];
	}
}

@end
