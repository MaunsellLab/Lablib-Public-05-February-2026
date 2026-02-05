//
//  SDReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDReactState.h"
#import "SDUtilities.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation SDReactState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRespTimeMSKey] -
                    [[task defaults] integerForKey:SDTooFastMSKey]];
}

- (NSString *)name;
{
    return @"SDReact";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];
	}
	if (![[task defaults] boolForKey:SDFixateKey]) {        // using the keyboard
        if (keyCode > -1) {                                 // key hit
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
	}
	else {
		if (![SDUtilities inWindow:fixWindow]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"SDSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
    return nil;
}

@end
