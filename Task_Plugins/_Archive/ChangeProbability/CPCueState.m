//
//  CPCueState.m
//  ChangeProbability
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "CPCueState.h"
#import "CPUtilities.h"

@implementation CPCueState

- (void)stateAction;
{
	cueMS = [[task defaults] integerForKey:CPCueMSKey];
	if (cueMS > 0) {
		[stimuli setCueSpot:YES location:trial.relevantSide];
		expireTime = [LLSystemUtil timeFromNow:cueMS];
		if ([[task defaults] boolForKey:CPDoSoundsKey]) {
			[[NSSound soundNamed:kFixOnSound] play];
		}
	}
}

- (NSString *)name {

    return @"Cue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:CPFixateKey] && ![CPUtilities inWindow:fixWindow]) {
		eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (cueMS <= 0 || [LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"PreSample"];
	}
	else {
		return nil;
    }
}

@end
