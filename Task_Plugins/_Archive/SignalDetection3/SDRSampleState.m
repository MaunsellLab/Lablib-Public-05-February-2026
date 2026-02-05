//
//  SDRSample.m
//  SignalDetection3
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRSampleState.h" 
#import "SDRUtilities.h"

@implementation SDRSampleState

- (void)stateAction;
{
	[stimuli presentStimulus:(currentStimType = kSampleStim)];
//    if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
//        [[NSSound soundNamed:kStimOnSound] play];
//    }
}

- (NSString *)name {

    return @"SDRSample";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if (![stimuli stimulusOn]) {
		return [[task stateSystem] stateNamed:@"SDRPostSample"];
	}
	if ([[task defaults] boolForKey:SDRFixateKey]) {
        if (![SDRUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
	}
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];
    }
    return nil;
}


@end
