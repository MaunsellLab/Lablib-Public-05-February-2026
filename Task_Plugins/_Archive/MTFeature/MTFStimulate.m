//
//  MTFStimulate.m
//  MTFeature
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFStimulate.h" 

@implementation MTFStimulate

- (void)stateAction;
{
	[stimuli startStimList];
	brokeDuringStim = YES;
}

- (NSString *)name {

    return @"MTFStimulate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTFFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"MTFBreak"];
	}
	if (![stimuli stimulusOn]) {
		eotCode = kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([stimuli targetPresented]) {
		tooFastExpire = [LLSystemUtil timeFromNow: [[task defaults] integerForKey:MTFTooFastMSKey]];
		return [[task stateSystem] stateNamed:@"MTFReact"];
	}
    return nil;
}


@end
