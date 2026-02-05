//
//  SDFixateState.m
//  SignalDetection
//
//  SDPreCueState.m
//	Created by John Maunsell on 2/25/06.
//	modified from SDPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006. All rights reserved.
//

#import "SDFixateState.h"
#import "SDDigitalOut.h"
#import "SDUtilities.h"

@implementation SDFixateState

- (void)stateAction {
	long fixJitterMS;
	long fixateMS = [[task defaults] integerForKey:SDFixateMSKey];
	long fixJitterPC = [[task defaults] integerForKey:SDFixJitterPCKey];
		
    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
        [[NSSound soundNamed:kFixateSound] setVolume:0.3];
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[task defaults] boolForKey:SDFixateKey]) {				// fixation required && fixated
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

    return @"SDFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([[task defaults] boolForKey:SDFixateKey] && ![SDUtilities inWindow:fixWindow]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"SDSample"];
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
