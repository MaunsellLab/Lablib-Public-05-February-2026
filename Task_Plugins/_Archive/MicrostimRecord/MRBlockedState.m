//
//  MRBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRBlockedState.h"

@implementation MRBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MRAcquireMSKey]];
}

- (NSString *)name {

    return @"MRBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:MRFixateKey] || ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"MRFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kMyEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
    return nil; 
}

@end
