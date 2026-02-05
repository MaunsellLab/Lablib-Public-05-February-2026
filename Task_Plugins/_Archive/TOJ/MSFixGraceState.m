//
//  MSFixGraceState.m
//  Microstim
//
//  Created by John Maunsell on 4/4/05.
//  Copyright 2005. All rights reserved.
//

#import "MSFixGraceState.h"


@implementation MSFixGraceState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"fixGrace"];  

	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSFixGraceMSKey]];
	if ([[task defaults] boolForKey:MSDoSoundsKey]) { //sma:why should we hear fixation sounds again, already heard in FixOn ?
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
		if ([fixWindow inWindowDeg:[task currentEyeDeg]])  {
			return [[task stateSystem] stateNamed:@"Fixate"];//In the case the previous state was LeverTouchState, its ok, we'll go to FixateState and from there to PrestimState 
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
