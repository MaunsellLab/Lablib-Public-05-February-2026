//
//  CUSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUSaccadeState.h"
#import "CUDigitalOut.h"


@implementation CUSaccadeState

- (void)stateAction {

    [stimuli reportReactionTime];
	[[task dataDoc] putEvent:@"saccade"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CUSaccadeTimeMSKey]];
	[digitalOut outputEvent:kSaccadeCode withData:kSaccadeCode];
}

- (NSString *)name {

    return @"CUSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}	
    if (![[task defaults] boolForKey:CUFixateKey]) {        // running on keyboard responses
        eotCode = kMyEOTCorrect;
        return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (eotCode == kMyEOTBroke) {				// got here by leaving fixWindow early (from stimulate)
		if ([LLSystemUtil timeIsPast:expireTime]) {
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([respWindow inWindowDeg:[task currentEyeDeg]])  {
			eotCode = kMyEOTEarlyToValid;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([wrongWindow inWindowDeg:[task currentEyeDeg]])  {
			eotCode = kMyEOTEarlyToInvalid;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		if ([respWindow inWindowDeg:[task currentEyeDeg]])  {
			eotCode = kMyEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}

// If he looks at the wrong window, we will count that as a miss (after some discusssion).
// Technically this should have its own EOT code
		
        if ([LLSystemUtil timeIsPast:expireTime]) {
//			if ([wrongWindow inWindowDeg:[task currentEyeDeg]])  {
//				eotCode = kMyEOTEarlyToInvalid;
//			}
//			else {
//				eotCode = kMyEOTMissed;
//			}
            eotCode = kMyEOTMissed;
            return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
    return nil;
}

@end
