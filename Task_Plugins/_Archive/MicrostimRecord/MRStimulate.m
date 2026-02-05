//
//  MRStimulate.m
//  MicrostimRecord
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRStimulate.h" 

@implementation MRStimulate

- (void)stateAction;
{
	[stimuli startStimSequence];
}

- (NSString *)name {
	
    return @"MRStimulate";
}

- (LLState *)nextState {
	
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"MRPoststimState"];
	}
	if ([[task defaults] boolForKey:MRFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}


@end
