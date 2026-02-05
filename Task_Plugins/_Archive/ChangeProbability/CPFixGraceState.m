//
//  CPFixGraceState.m
//  ChangeProbability
//
//  Copyright 2006. All rights reserved.
//

#import "CPFixGraceState.h"
#import "CPUtilities.h"

@implementation CPFixGraceState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPFixGraceMSKey]];
	if ([[task defaults] boolForKey:CPDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"Fix Grace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if ([CPUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"Precue"];
		}
		else {
			eotCode = extendedEotCode = kEOTIgnored;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		return nil;
    }
}

@end
