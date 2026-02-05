//
//  CUCueState.m
//  CuedUncued
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "CUCueState.h"

@implementation CUCueState

- (void)stateAction;
{
	cueMS = [[task defaults] integerForKey:((trial.instructTrial)? CUCueInstructMSKey : CUCueMSKey)];
	if (cueMS > 0) {
		[stimuli setCueSpot:YES location:trial.attendLoc];
		expireTime = [LLSystemUtil timeFromNow:cueMS];
		[[task dataDoc] putEvent:@"cueOn"];
	}
}

- (NSString *)name {

    return @"CUCue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:CUFixateKey] && brokeFixation(fixWindow, fixStartDeg)) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (cueMS <= 0 || [LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"CUPrestim"];
	}
	else {
		return nil;
    }
}

@end
