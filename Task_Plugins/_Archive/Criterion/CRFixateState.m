//
//  CRFixateState.m
//  Criterion
//
//  CRPreCueState.m
//	Created by John Maunsell on 2/25/06.
//	modified from CRPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006. All rights reserved.
//

#import "CRFixateState.h"
#import "CRDigitalOut.h"
#import "CRUtilities.h"

@implementation CRFixateState

- (void)stateAction {
	long fixDurBase, fixJitterMS;
	long fixateMS = [[task defaults] integerForKey:CRFixateMSKey];
	long fixJitterPC = [[task defaults] integerForKey:CRFixJitterPCKey];
		
    if ([[task defaults] boolForKey:CRDoSoundsKey]) {
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[task defaults] boolForKey:CRFixateKey]) {				// fixation required && fixated
		[digitalOut outputEvent:0x0020 withData:0x0021];
		[[task dataDoc] putEvent:@"fixate"];
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
				delayMS:fixateMS * 0.8];
	}
	
	if (fixJitterPC > 0){
		fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
		fixDurBase = fixateMS - fixJitterMS;
		fixateMS = fixDurBase + (rand() % (2 * fixJitterMS + 1));
	}
	
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"CRFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:CRFixateKey] && ![CRUtilities inWindow:fixWindow]) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"CRStimulate"];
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
