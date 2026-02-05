//
//  CPSampleState.m
//  ChangeProbability
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPSampleState.h" 
#import "CPUtilities.h"

@implementation CPSampleState

- (void)stateAction;
{
	[stimuli startStimulus:kSampleOnCode trialDesc:trial];
    if ([[task defaults] boolForKey:CPDoSoundsKey]) {
        [[NSSound soundNamed:kStimOnSound] play];
    }
}

- (NSString *)name {

    return @"Sample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:CPFixateKey] && ![CPUtilities inWindow:fixWindow]) {
		eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if (![stimuli stimulusOn]) {                    // never reaponded: fail
		return [[task stateSystem] stateNamed:@"Delay"];
	}
    return nil;
}


@end
