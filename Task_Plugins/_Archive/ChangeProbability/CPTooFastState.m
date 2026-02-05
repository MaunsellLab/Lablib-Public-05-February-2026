//
//  CPTooFastState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPTooFastState.h"
#import "CPUtilities.h"

@implementation CPTooFastState

- (void)stateAction;
{	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPTooFastMSKey]];
}

- (NSString *)name {

    return @"TooFast";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if (![[task defaults] boolForKey:CPFixateKey] && keyboardDetect > -1) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    if (![CPUtilities inWindow:fixWindow]) { // started a saccade after target onset
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {				// never reaponded: fail
		return [[task stateSystem] stateNamed:@"React"];
	}
    return nil;
}

@end
