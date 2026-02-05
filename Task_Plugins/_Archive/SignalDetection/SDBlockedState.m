//
//  SDBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDBlockedState.h"
#import "SDUtilities.h"

@implementation SDBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDAcquireMSKey]];
}

- (NSString *)name {

    return @"SDBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:SDFixateKey] || ![SDUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"SDFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
    return nil; 
}

@end
