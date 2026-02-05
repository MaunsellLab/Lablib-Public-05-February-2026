//
//  DCSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCSaccadeState.h"


@implementation DCSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:DCSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"DCSaccade";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (eotCode == kEOTBroke) {				// got here by leaving fixWindow early (from stimulate)
//		if ([respWindows[0] inWindowDeg:[task currentEyeDeg]])  {
		if ([respWindows inWindowDeg:[task currentEyeDeg]])  {
			eotCode = kEOTWrong;
			return [[task stateSystem] stateNamed:@"Endtrial"];;
		}
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"Endtrial"];;
		}
	}
	else {
//		if ([respWindows[0] inWindowDeg:[task currentEyeDeg]])  {
		if ([respWindows inWindowDeg:[task currentEyeDeg]])  {
			eotCode = kEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];;
		}
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTFailed;
			return [[task stateSystem] stateNamed:@"Endtrial"];;
		}
	}
    return nil;
}

@end
