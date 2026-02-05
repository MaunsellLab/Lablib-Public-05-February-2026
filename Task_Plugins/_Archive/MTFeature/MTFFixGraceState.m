//
//  MTFFixGraceState.m
//  MTFeature
//
//  Copyright 2006. All rights reserved.
//

#import "MTFFixGraceState.h"


@implementation MTFFixGraceState

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"MTFFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if ([fixWindow inWindowDeg:[task currentEyeDeg]])  {
			return [[task stateSystem] stateNamed:@"MTFPrecue"];
		}
		else {
//			eotCode = kEOTIgnored;
//			return [[task stateSystem] stateNamed:@"Endtrial"];
			return [[task stateSystem] stateNamed:@"MTFFixon"];
		}
	}
	else {
		return nil;
    }
}

@end
