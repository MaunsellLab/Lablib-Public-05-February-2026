//
//  OCFixGraceState.m
//  OrientationChange
//
//  Copyright 2006. All rights reserved.
//

#import "OCFixGraceState.h"
#import "OCUtilities.h"

@implementation OCFixGraceState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCFixGraceMSKey]];
	if ([[task defaults] boolForKey:OCDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"OCFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if ([OCUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"OCFixate"];
		}
		else {
			eotCode = kMyEOTIgnored;
			return [[task stateSystem] stateNamed:@"Endtrial"];;
		}
	}
	else {
		return nil;
    }
}

@end
