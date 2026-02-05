//
//  CUBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUBlockedState.h"

@implementation CUBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CUAcquireMSKey]];
}

- (NSString *)name {

    return @"CUBlocked";
}

- (LLState *)nextState {

	if ([[task defaults] boolForKey:CUFixateKey] && brokeFixation(fixWindow, fixStartDeg)) {
		return [[task stateSystem] stateNamed:@"CUFixon"];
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
