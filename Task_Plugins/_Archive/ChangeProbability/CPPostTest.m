//
//  CPPostTest.m
//  ChangeProbability
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPPostTest.h"
#import "CPUtilities.h"

@implementation CPPostTest

- (void)stateAction {

	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPPostTestTimeMSKey]];
}

- (NSString *)name {

    return @"PostTest";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if (![[task defaults] boolForKey:CPFixateKey] && keyboardDetect > -1) {
        eotCode = extendedEotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	if ([[task defaults] boolForKey:CPFixateKey] && ![CPUtilities inWindow:fixWindow]) {
		eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"TooFast"];
	}
	else {
		return nil;
    }
}

@end
