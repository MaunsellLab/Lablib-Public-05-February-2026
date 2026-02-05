//
//  OCCueState.m
//  OrientationChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "OCCueState.h"

@implementation OCCueState

- (void)stateAction;
{
	cueMS = [[task defaults] integerForKey:((trial.instructTrial)? OCCueInstructMSKey : OCCueMSKey)];
	if (cueMS > 0) {
		[stimuli setCueSpot:YES location:trial.attendLoc];
		expireTime = [LLSystemUtil timeFromNow:cueMS];
		[[task dataDoc] putEvent:@"cueOn"];
	}
}

- (NSString *)name {

    return @"OCCue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:OCFixateKey] && brokeFixation(fixWindow, fixStartDeg)) {
		eotCode = kMyEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (cueMS <= 0 || [LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"OCPrestim"];
	}
	else {
		return nil;
    }
}

@end
