//
//  MTFCueState.m
//  MTFeature
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "MTFCueState.h"

@implementation MTFCueState

- (void)stateAction;
{
	cueMS = [[task defaults] integerForKey:MTFCueMSKey];
	if (cueMS > 0) {	
		[stimuli setCueSpot:YES location:kOutsideRFLoc];
		expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFCueMSKey]];
		[[task dataDoc] putEvent:@"cueOn"];
	}
}

- (NSString *)name {

    return @"MTFCue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MTFFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (cueMS <= 0 || [LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTFPrestim"];
	}
	else {
		return nil;
    }
}

@end
