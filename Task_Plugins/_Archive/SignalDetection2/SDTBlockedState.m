//
//  SDTBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTBlockedState.h"
#import "SDTUtilities.h"

@implementation SDTBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDTAcquireMSKey]];
}

- (NSString *)name {

    return @"SDTBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:SDTFixateKey] || ![SDTUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"SDTFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
    return nil; 
}

@end
