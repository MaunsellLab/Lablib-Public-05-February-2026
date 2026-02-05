//
//  OCFixateState.m
//  OrientationChange
//
//  OCPreCueState.m
//	Created by John Maunsell on 2/25/06.
//	modified from OCPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006. All rights reserved.
//

#import "OCFixateState.h"
#import "OCDigitalOut.h"
#import "OCUtilities.h"

@implementation OCFixateState

- (void)stateAction {
	long fixDurBase, fixJitterMS;
	long fixateMS = [[task defaults] integerForKey:OCFixateMSKey];
	long fixJitterPC = [[task defaults] integerForKey:OCFixJitterPCKey];
		
	if ([[task defaults] boolForKey:OCFixateKey]) {				// fixation required && fixated
		[digitalOut outputEvent:0x0020 withData:0x0021];
		[[task dataDoc] putEvent:@"fixate"];
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
				delayMS:fixateMS * 0.8];
		if ([[task defaults] boolForKey:OCDoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	
	if (fixJitterPC > 0){
		fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
		fixDurBase = fixateMS - fixJitterMS;
		fixateMS = fixDurBase + (rand() % (2 * fixJitterMS + 1));
	}
	
	expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"OCFixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([[task defaults] boolForKey:OCFixateKey] && ![OCUtilities inWindow:fixWindow]) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"OCStimulate"];
	}
	return nil;
}

- (void)updateCalibration;
{
	if ([OCUtilities inWindow:fixWindow]) {
		[[task eyeCalibrator] updateCalibration:[task currentEyeDeg]];
	}
}


@end
