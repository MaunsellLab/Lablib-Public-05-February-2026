//
//  PDFixGraceState.m
//  PrefrontalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "PDFixGraceState.h"
#import "PDUtilities.h"

@implementation PDFixGraceState

- (void)stateAction;
{
	keyCode = -1;
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"PDFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:PDFixateKey] || [PDUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"PDFixate"];
		}
		else {
			eotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"PDEndtrial"];;
		}
	}
	else {
		return nil;
    }
}

@end
