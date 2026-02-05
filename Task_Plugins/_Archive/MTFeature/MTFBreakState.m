//
//  MTFBreakState.m
//  MTFeature
//
//  Created by Joonyeol Lee on 9/5/07.
//  Copyright 2007. All rights reserved.
//

#import "MTFBreakState.h"


@implementation MTFBreakState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"break"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTFBreak";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([respWindow inWindowDeg:[task currentEyeDeg]])  {
		eotCode = kEOTFalseAlarm;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTBroke;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
    return nil;
}

@end
