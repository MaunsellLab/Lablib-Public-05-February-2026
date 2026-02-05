//
//  SDTFixGraceState.m
//  SignalDetection2
//
//  Copyright 2006. All rights reserved.
//

#import "SDTFixGraceState.h"
#import "SDTUtilities.h"

@implementation SDTFixGraceState

- (void)stateAction;
{
	keyCode = -1;
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDTFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"SDTFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:SDTFixateKey] || [SDTUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"SDTFixate"];
		}
		else {
			eotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
		}
	}
	else {
		return nil;
    }
}

@end
