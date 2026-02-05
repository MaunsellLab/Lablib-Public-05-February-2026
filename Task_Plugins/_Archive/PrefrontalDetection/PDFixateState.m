//
//  PDFixateState.m
//  PrefrontalDetection
//
//  PDPreCueState.m
//	Created by John Maunsell on 2/25/06.
//	modified from PDPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006. All rights reserved.
//

#import "PDFixateState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

@implementation PDFixateState

- (void)stateAction {
	long fixJitterMS;
	long fixateMS = [[task defaults] integerForKey:PDFixateMSKey];
	long fixJitterPC = [[task defaults] integerForKey:PDFixJitterPCKey];
		
    if ([[task defaults] boolForKey:PDDoSoundsKey]) {
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[task defaults] boolForKey:PDFixateKey]) {				// fixation required && fixated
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

    return @"PDFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([[task defaults] boolForKey:PDFixateKey] && ![PDUtilities inWindow:fixWindow]) {
		eotCode = kEOTBroke;
        incompleteCode = kBreak;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"PDGoalon"];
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
