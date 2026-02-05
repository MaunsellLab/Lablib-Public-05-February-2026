//
//  SDTSample.m
//  SignalDetection2
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTSampleState.h" 
#import "SDTUtilities.h"

@implementation SDTSampleState

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kSampleStim)];
//    if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {

    return @"SDTSample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDTPostSample"];
	}
	if ([[task defaults] boolForKey:SDTFixateKey]) {
        if (![SDTUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDTEndtrial"];
    }
    return nil;
}


@end
