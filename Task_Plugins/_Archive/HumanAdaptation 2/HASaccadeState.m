//
//  HASaccadeState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HASaccadeState.h"


@implementation HASaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HASaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"Saccade";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return stateSystem->endtrial;
	}
	/*if ([respWindows[trial.stimulusInterval] inWindowDeg:[task currentEyeDeg]])  {
		eotCode = kEOTCorrect;
		return stateSystem->endtrial;
	}
	if ([respWindows[1 - trial.stimulusInterval] inWindowDeg:[task currentEyeDeg]])  {
		eotCode = kEOTWrong;
		return stateSystem->endtrial;
	}*/
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTFailed;
		return stateSystem->endtrial;
	}
    return nil;
}

@end
