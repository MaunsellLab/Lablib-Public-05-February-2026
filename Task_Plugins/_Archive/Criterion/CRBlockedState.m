//
//  CRBlockedState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRBlockedState.h"
#import "CRUtilities.h"

@implementation CRBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRAcquireMSKey]];
}

- (NSString *)name {

    return @"CRBlocked";
}

- (LLState *)nextState {

	if (![[task defaults] boolForKey:CRFixateKey] || ![CRUtilities inWindow:fixWindow]) {
		return [[task stateSystem] stateNamed:@"CRFixon"];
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
