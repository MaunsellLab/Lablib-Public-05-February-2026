//
//  MTANBPreCueState.m
//  MTAttendNormB
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "MTANBPreCueState.h"


@implementation MTANBPreCueState

- (void)stateAction {

	long preCueMS = [[task defaults] integerForKey:MTANBPrecueMSKey];
	
	if (preCueMS > 0) {
		preCueMS = preCueMS * 0.5 + (rand() % preCueMS);
	}	
	if ([[task defaults] boolForKey:MTANBFixateKey]) {				// fixation required && fixated
		[[task dataDoc] putEvent:@"fixate"];
		[digitalOut outputEvent:kPlexonFixate withData:0xffff]; 
		[scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil
				delayMS:preCueMS * 0.8];
		if ([[task defaults] boolForKey:MTANBDoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	expireTime = [LLSystemUtil timeFromNow:preCueMS];
}

- (NSString *)name {

    return @"Precue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTANBFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Cue"];
	}
	return nil;
}

- (void)updateCalibration;
{
	if ([fixWindow inWindowDeg:[task currentEyeDeg]]) {
		[[task eyeCalibrator] updateCalibration:[task currentEyeDeg]];
	}
}


@end
