//
//  OCBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCBlockedState.h"
#import "OCUtilities.h"

@implementation OCBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCAcquireMSKey]];
}

- (NSString *)name {

    return @"OCBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:OCFixateKey] || ![OCUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"OCFixon"];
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
