//
//  SDSample.m
//  SignalDetection
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDSampleState.h" 
#import "SDUtilities.h"

@implementation SDSampleState

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kSampleStim)];
//    if ([[task defaults] boolForKey:SDDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {

    return @"SDSample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDPostSample"];
	}
	if ([[task defaults] boolForKey:SDFixateKey]) {
        if (![SDUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
    return nil;
}


@end
