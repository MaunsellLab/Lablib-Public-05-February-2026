//
//  HAFixonState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAFixonState.h"

@implementation HAFixonState

- (void)stateAction {
	
	[stimuli setFixSpot:YES];
    [[task synthDataDevice] doLeverDown];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HAAcquireMSKey]];
	if ([[task defaults] boolForKey:HADoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"Fixon";
}

- (LLState *)nextState {
	
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:HAFixateKey] && ![[task defaults] boolForKey:HALeverKey]) { 
		return [[task stateSystem] stateNamed:@"Prestim"];
	}
	if ([[task defaults] boolForKey:HAFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]])  {
		return [[task stateSystem] stateNamed:@"FixGrace"];
    }
	if ([[task defaults] boolForKey:HALeverKey]) { // && [stimuli responseButtonDown])  {
		return [[task stateSystem] stateNamed:@"Lever"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		return nil;
    }
}

@end
