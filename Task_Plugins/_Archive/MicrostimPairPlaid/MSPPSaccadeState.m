//
//  MSPPSaccadeState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPSaccadeState.h"


@implementation MSPPSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"Saccade";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([respWindows[0] inWindowDeg:[task currentEyeDeg]])  {
		selectedInterval = 0;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([respWindows[1] inWindowDeg:[task currentEyeDeg]])  {
		selectedInterval = 1;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
