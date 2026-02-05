//
//  SDTFixateState.m
//  SignalDetection2
//
//  SDTPreCueState.m
//	Created by John Maunsell on 2/25/06.
//	modified from SDTPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006. All rights reserved.
//

#import "SDTFixateState.h"
#import "SDTDigitalOut.h"
#import "SDTUtilities.h"

@implementation SDTFixateState

- (void)stateAction {
	long fixJitterMS;
	long fixateMS = [[task defaults] integerForKey:SDTFixateMSKey];
	long fixJitterPC = [[task defaults] integerForKey:SDTFixJitterPCKey];
		
    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
        [[NSSound soundNamed:kFixateSound] setVolume:0.3];
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[task defaults] boolForKey:SDTFixateKey]) {				// fixation required && fixated
		[digitalOut outputEvent:kFixateDigitOutCode withData:(kFixateDigitOutCode+1)];
		[[task dataDoc] putEvent:@"fixate"];
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
				delayMS:fixateMS * 0.8];
	}
	if (fixJitterPC > 0){
		fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
		fixateMS += rand() % (fixJitterMS + 1);
	}	
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"SDTFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDTFixateKey] && ![SDTUtilities inWindow:fixWindow]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"SDTSample"];
	}
	return nil;
}

- (void)updateCalibration;
{
    long eyeIndex;
    
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        if ([fixWindow inWindowDeg:([task currentEyesDeg])[eyeIndex]]) {
            [[task eyeCalibrator] updateCalibration:([task currentEyesDeg])[eyeIndex] forEye:eyeIndex];
        }
    }
}


@end
