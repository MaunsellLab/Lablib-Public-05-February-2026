//
//  SDRFixGraceState.m
//  SignalDetection3
//
//  Copyright 2006. All rights reserved.
//

#import "SDRFixGraceState.h"
#import "SDRUtilities.h"

@implementation SDRFixGraceState

- (void)stateAction;
{
	keyCode = -1;
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"SDRFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:SDRFixateKey] || [SDRUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"SDRFixate"];
		}
		else {
			eotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"SDREndtrial"];;
		}
	}
	else {
		return nil;
    }
}

@end
