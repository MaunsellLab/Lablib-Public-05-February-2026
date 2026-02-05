//
//  MTANBStimulate.m
//  MTAttendNormB
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBStimulate.h" 

@implementation MTANBStimulate

- (void)stateAction;
{
	[stimuli startStimList];
}

- (NSString *)name {

    return @"Stimulate";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTANBFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"Saccade"];	// false alarm, see where he goes to
	}
	if (![stimuli stimulusOn]) {					// catch trial
		eotCode = extendedEotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([stimuli targetPresented]) {				// target had been presented
		return [[task stateSystem] stateNamed:@"React"];
	}
    return nil;
}


@end
