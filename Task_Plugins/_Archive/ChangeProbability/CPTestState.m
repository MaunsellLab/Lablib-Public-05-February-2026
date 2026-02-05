//
//  CPTestState
//  ChangeProbability
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPTestState.h" 
#import "CPUtilities.h"

@implementation CPTestState

- (void)stateAction;
{
	[stimuli startStimulus:kTestOnCode trialDesc:trial];
    if ([[task defaults] boolForKey:CPDoSoundsKey]) {
        [[NSSound soundNamed:kStimOnSound] play];
    }
}

- (NSString *)name {

    return @"Test";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if (![[task defaults] boolForKey:CPFixateKey] && keyboardDetect > -1) {
        eotCode = extendedEotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	if ([[task defaults] boolForKey:CPFixateKey] && ![CPUtilities inWindow:fixWindow]) {
		eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if (![stimuli stimulusOn]) {				// never reaponded: fail
		return [[task stateSystem] stateNamed:@"PostTest"];
	}
    return nil;
}


@end
