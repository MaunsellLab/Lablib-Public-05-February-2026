//
//  SDRBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRBlockedState.h"
#import "SDRUtilities.h"

@implementation SDRBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRAcquireMSKey]];
}

- (NSString *)name {

    return @"SDRBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:SDRFixateKey] || ![SDRUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"SDRFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
    return nil; 
}

@end
