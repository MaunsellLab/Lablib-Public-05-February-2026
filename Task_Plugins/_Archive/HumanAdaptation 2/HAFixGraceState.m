//
//  HAFixGraceState.m
//  HumanAdaptation
//
//  Created by John Maunsell on 4/4/05.
//  Copyright 2005. All rights reserved.
//

#import "HAFixGraceState.h"


@implementation HAFixGraceState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HAFixGraceMSKey]];
	fixated = YES;
	if ([[task defaults] boolForKey:HADoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"FixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:HALeverKey] || hadLeverDown) {
			return [[task stateSystem] stateNamed:@"Prestim"];
		}
		else if ([stimuli responseButtonDown]) {
			return [[task stateSystem] stateNamed:@"Lever"];
		}
		else if (![fixWindow inWindowDeg:[task currentEyeDeg]]) {
			eotCode = kEOTBroke;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		else {
			eotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		return nil;
    }
}

@end
