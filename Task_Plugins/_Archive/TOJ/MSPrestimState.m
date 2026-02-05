//
//  MSPrestimState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPrestimState.h"

//#define 	kCalibrationDelayMS		150

@implementation MSPrestimState

- (void)stateAction {

	long newExpireTime;
//MSMaxFirstGreenOnJitterMS
	long originalPreIntervalMS = [[task defaults] integerForKey:MSPreintervalMSKey]; //the duration FP is on until stimulus pair 1 appears
	long maxJitterMS= [[task defaults] integerForKey:MSMaxPreintervalJitterMSKey];
	newExpireTime= originalPreIntervalMS + rand() % (maxJitterMS+1);

	
	[[task dataDoc] putEvent:@"preStimuli"];
	//expireTime = [LLSystemUtil timeFromNow:preIntervalMS]; //the duration monkey's eye is at FP on until stimulus pair 1 appears
	
	expireTime = [LLSystemUtil timeFromNow: newExpireTime];
	
	//
	
	
	// long originalExpireTime= [[task defaults] integerForKey:MSSecondPairOnDurMSKey];
	//long maxJitterMS= [[task defaults] integerForKey:MSMaxSecondPairOnJitterMSKey];
	
	//newExpireTime= originalExpireTime + rand() % (maxJitterMS+1);
//	NSLog(@"MEHDI's newExpireTime is %d", newExpireTime);
	//expireTime = [LLSystemUtil timeFromNow: newExpireTime];
	
	//expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSSecondPairOnDurMSKey]];
	
	//
	
	
	
//	[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
//			delayMS:originalPreIntervalMS * 0.8]; //dont know exactly what it does, but seems like important! Now i know: waits for the last 20% time duration of this period so the eye location has become stabilised and uses that info for updating the calibration
	
	[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
				delayMS:newExpireTime * 0.8]; //the whole period in this state (as it jitters is) newExpireTime
}

- (NSString *)name {

    return @"Prestim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
		
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) {
		[[task dataDoc] putEvent:@"leverIsUp"];
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"]; 
		
	}	
	
	if ([LLSystemUtil timeIsPast:expireTime]) {
	
		return [[task stateSystem] stateNamed:@"IntervalOne"];
	}
	return nil;
}

- (void)updateCalibration {
	
	if ([fixWindow inWindowDeg:[task currentEyeDeg]]) {
		[[task eyeCalibrator] updateCalibration:[task currentEyeDeg]];
	}
}


@end
