//
//  CRFixGraceState.m
//  Criterion
//
//  Copyright 2006. All rights reserved.
//

#import "CRFixGraceState.h"
#import "CRUtilities.h"

@implementation CRFixGraceState

- (void)stateAction;
{
	keyCode = -1;
	[[task dataDoc] putEvent:@"fixGrace"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRFixGraceMSKey]];
}

- (NSString *)name;
{
    return @"CRFixGrace";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![[task defaults] boolForKey:CRFixateKey] || [CRUtilities inWindow:fixWindow])  {
			return [[task stateSystem] stateNamed:@"CRFixate"];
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
