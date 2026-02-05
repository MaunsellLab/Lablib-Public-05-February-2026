//
//  OCStimulate.m
//  OrientationChange
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStimulate.h" 
#import "OCUtilities.h"

@implementation OCStimulate

- (void)stateAction;
{
	[stimuli startStimSequence];
}

- (NSString *)name {

    return @"OCStimulate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([stimuli targetPresented]) {
		return [[task stateSystem] stateNamed:@"OCTooFast"];
	}
	if ([[task defaults] boolForKey:OCFixateKey] && ![OCUtilities inWindow:fixWindow]) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"OCSaccade"];;
	}
	if (![stimuli stimulusOn]) {
		eotCode = kMyEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}


@end
