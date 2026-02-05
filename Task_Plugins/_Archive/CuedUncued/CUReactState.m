//
//  CUReactState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUReactState.h"
#import "CUUtilityFunctions.h"

#define kAlpha		2.5
#define kBeta		2.0

@implementation CUReactState

- (void)stateAction;
{

	[[task dataDoc] putEvent:@"react"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CURespTimeMSKey] -
                    [[task defaults] integerForKey:CUTooFastMSKey]];
}

- (NSString *)name {

    return @"CUReact";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:CUFixateKey]) {
        if (keyboardDetect > -1) {
            return [[task stateSystem] stateNamed:@"CUSaccade"];
        }
	}
	else {
		if (brokeFixation(fixWindow, fixStartDeg)) {                     // started a saccade
			return [[task stateSystem] stateNamed:@"CUSaccade"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kMyEOTMissed;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil;
}

@end
