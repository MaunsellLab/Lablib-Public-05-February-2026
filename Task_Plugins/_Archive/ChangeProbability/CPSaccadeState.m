//
//  CPSaccadeState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPSaccadeState.h"
#import "CPUtilities.h"

@implementation CPSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kSaccadeCode withData:0x0];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"Saccade";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    if ([CPUtilities inWindow:respWindows[kCorrectLoc]])  {     // went to correct location
        if (trial.sideChangeDeg[trial.probeSide] > 0.0) {
            eotCode = extendedEotCode = kEOTCorrect;
        }
        else {
            eotCode = extendedEotCode = kEOTWrong;
        }
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    if ([CPUtilities inWindow:respWindows[kWrongLoc]])  {       // went to wrong location
        eotCode = extendedEotCode = kEOTWrong;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {                 // went to neither response window
        eotCode = extendedEotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
