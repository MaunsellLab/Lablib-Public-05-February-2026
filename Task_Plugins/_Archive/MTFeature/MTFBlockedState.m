//
//  MTFBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFBlockedState.h"

@implementation MTFBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFAcquireMSKey]];
}

- (NSString *)name {

    return @"MTFBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:MTFFixateKey] || ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"MTFFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil; 
}

@end
