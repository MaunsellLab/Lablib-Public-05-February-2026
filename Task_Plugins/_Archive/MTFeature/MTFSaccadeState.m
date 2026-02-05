//
//  MTFSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFSaccadeState.h"


@implementation MTFSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kPlexonSaccade withData:0xFFFF]; 
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"MTFSaccade";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTForceQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([respWindow inWindowDeg:[task currentEyeDeg]])  {
		if ([LLSystemUtil timeIsPast:tooFastExpire]) {
			eotCode = kEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		else {
			eotCode = kEOTBroke;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
