//
//  OCReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCReactState.h"
#import "UtilityFunctions.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation OCReactState

- (void)stateAction;
{

	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCRespTimeMSKey] -
                    [[task defaults] integerForKey:OCTooFastMSKey]];
}

- (NSString *)name {

    return @"OCReact";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:OCFixateKey]) {
        if (keyboardDetect > -1) {
            return [[task stateSystem] stateNamed:@"OCSaccade"];
        }
	}
	else {
		if (brokeFixation(fixWindow, fixStartDeg)) {                     // started a saccade
			return [[task stateSystem] stateNamed:@"OCSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kMyEOTMissed;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}

@end
