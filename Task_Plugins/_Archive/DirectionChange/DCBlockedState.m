//
//  DCBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCBlockedState.h"

@implementation DCBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:DCAcquireMSKey]];
}

- (NSString *)name {

    return @"DCBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:DCFixateKey] || ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"DCFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil; 
}

@end
