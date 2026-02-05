//
//  MTANBSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBSaccadeState.h"


@implementation MTANBSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kPlexonSaccade withData:0xFFFF]; 
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANBSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"Saccade";
}

- (LLState *)nextState {

	long index;
	
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	for (index = 0; index < kNumStim; index++) {
		if ([respWindows[index] inWindowDeg:[task currentEyeDeg]])  {
			if (index == trial.attendLoc) {					// went to correct window
				if ([stimuli targetPresented]) {			// correct response
					eotCode = extendedEotCode = kEOTCorrect;
				}
				else {										// false alarm
					eotCode = kEOTBroke;
					extendedEotCode = kEOTEarly;
				}
			}
			else {											// went to wrong window
				eotCode = kEOTWrong;
				extendedEotCode = ([stimuli isTargetActiveAtIndex:index]) ? kEOTDistractor : kEOTWrong;
			}
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (![stimuli targetPresented]) {					// left fixation early, but got to no window
			eotCode = extendedEotCode = kEOTBroke;
		}
		else {												// target presented, no response
			eotCode = extendedEotCode = kEOTFailed;
		}
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
