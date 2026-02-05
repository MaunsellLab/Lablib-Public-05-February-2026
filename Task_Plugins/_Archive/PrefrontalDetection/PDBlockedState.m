//
//  PDBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDBlockedState.h"
#import "PDUtilities.h"

@implementation PDBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDAcquireMSKey]];
}

- (NSString *)name {

    return @"PDBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:PDFixateKey] || ![PDUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"PDFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    return nil; 
}

@end
