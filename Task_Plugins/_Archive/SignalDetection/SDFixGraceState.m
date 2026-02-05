//
//  SDFixGraceState.m
//  SignalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "SDFixGraceState.h"
#import "SDUtilities.h"

@implementation SDFixGraceState

- (void)stateAction;
{
	keyCode = -1;
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"SDFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:SDFixateKey] || [SDUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"SDFixate"];
		}
		else {
			eotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"SDEndtrial"];;
		}
	}
	else {
		return nil;
    }
}

@end
