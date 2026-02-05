//
//  SDRReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRReactState.h"
#import "SDRUtilities.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation SDRReactState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRRespTimeMSKey] -
                    [[task defaults] integerForKey:SDRTooFastMSKey]];
}

- (NSString *)name;
{
    return @"SDRReact";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if (![[task defaults] boolForKey:SDRFixateKey]) {        // using the keyboard
        if (keyCode > -1) {                                 // key hit
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
	}
	else {
		if (![SDRUtilities inWindow:fixWindow]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"SDRSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
    return nil;
}

@end
