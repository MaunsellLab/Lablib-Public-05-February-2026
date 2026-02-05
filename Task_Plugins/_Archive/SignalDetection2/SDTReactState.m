//
//  SDTReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTReactState.h"
#import "SDTUtilities.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation SDTReactState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDTRespTimeMSKey] -
                    [[task defaults] integerForKey:SDTTooFastMSKey]];
}

- (NSString *)name;
{
    return @"SDTReact";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if (![[task defaults] boolForKey:SDTFixateKey]) {        // using the keyboard
        if (keyCode > -1) {                                 // key hit
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
	}
	else {
		if (![SDTUtilities inWindow:fixWindow]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"SDTSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
    return nil;
}

@end
