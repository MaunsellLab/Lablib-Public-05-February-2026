//
//  DCTUNStimulate.m
//  DCTuning
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCTUNStimulate.h" 

@implementation DCTUNStimulate

- (void)stateAction;
{
	[stimuli startStimList];
}

- (NSString *)name {

    return @"Stimulate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:DCTUNFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![stimuli stimulusOn]) {
		eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}


@end
