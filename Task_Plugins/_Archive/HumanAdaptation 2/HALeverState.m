//
//  HALeverState.m
//  HumanAdaptation
//
//  Created by John Maunsell on 4/4/05.
//  Copyright 2005. All rights reserved.
//

#import "HALeverState.h"


@implementation HALeverState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HAFixGraceMSKey]];
	hadLeverDown = YES;
	if ([[task defaults] boolForKey:HADoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"Lever";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:HAFixateKey]) {
			return [[task stateSystem] stateNamed:@"Prestim"];
		}
		else if ([fixWindow inWindowDeg:[task currentEyeDeg]]) {
			if (!fixated) {
				return [[task stateSystem] stateNamed:@"FixGrace"];
			}
			else {
				return [[task stateSystem] stateNamed:@"Prestim"];
			}
		}
		else if (fixated && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
			eotCode = kEOTIgnored;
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
