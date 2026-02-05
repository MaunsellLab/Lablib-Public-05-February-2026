//
//  SDSCueState.m
//  OrientationChange
//
//  Created by John Maunsell on 2/25/06.
//  Copyright 2006. All rights reserved.
//

#import "SDSCueState.h"

@implementation SDSCueState

- (void)stateAction;
{
	cueMS = [[task defaults] integerForKey:SDSCueMSKey];
	if (cueMS > 0) {
		[stimuli setCueSpot:YES location:trial.attendLoc];
		expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDSCueMSKey]];
		if ([[task defaults] boolForKey:SDSDoSoundsKey]) {
			[[NSSound soundNamed:kFixOnSound] play];
		}
		[[task dataDoc] putEvent:@"cueOn"];
	}
}

- (NSString *)name {

    return @"SDSCue";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return stateSystem->endtrial;
	}
	if ([[task defaults] boolForKey:SDSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return stateSystem->endtrial;
	}
	if (cueMS <= 0 || [LLSystemUtil timeIsPast:expireTime]) {
		return stateSystem->prestim;
	}
	else {
		return nil;
    }
}

@end
