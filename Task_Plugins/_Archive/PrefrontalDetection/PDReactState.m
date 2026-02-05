//
//  PDReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDReactState.h"
#import "PDUtilities.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation PDReactState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDRespTimeMSKey] -
                    [[task defaults] integerForKey:PDTooFastMSKey]];
}

- (NSString *)name;
{
    return @"PDReact";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if (![[task defaults] boolForKey:PDFixateKey]) {        // using the keyboard
        if (keyCode > -1) {                                 // key hit
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"PDEndtrial"];
        }
	}
	else {
		if (![PDUtilities inWindow:fixWindow]) {   // started a saccade
			return [[task stateSystem] stateNamed:@"PDSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    return nil;
}

@end
