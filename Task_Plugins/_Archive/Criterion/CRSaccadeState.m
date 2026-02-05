//
//  CRSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRSaccadeState.h"
#import "CRDigitalOut.h"
#import "CRUtilities.h"

@implementation CRSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:0x0050 withData:0x0051];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"CRSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (eotCode == kMyEOTBroke) {				// got here by leaving fixWindow early (from stimulate)
        if (![[task defaults] boolForKey:CRFixateKey]) {
			eotCode = kMyEOTBroke;
			return [[task stateSystem] stateNamed:@"Endtrial"];
        }
		if ([CRUtilities inWindow:respWindow]) {
            eotCode = (trial.validTrial) ? kMyEOTEarlyToValid : kMyEOTEarlyToInvalid;
 			return [[task stateSystem] stateNamed:@"Endtrial"];
        }
		if ([CRUtilities inWindow:wrongWindow]) {
            eotCode = (trial.validTrial) ? kMyEOTEarlyToInvalid: kMyEOTEarlyToValid;
 			return [[task stateSystem] stateNamed:@"Endtrial"];
        }
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kMyEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		if ([CRUtilities inWindow:respWindow]) {
			eotCode = kMyEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([CRUtilities inWindow:wrongWindow]) {
//			eotCode = kMyEOTIgnored;                    // for Thomas's keyboard testing
            eotCode = (trial.validTrial) ? kMyEOTEarlyToInvalid: kMyEOTEarlyToValid;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kMyEOTMissed;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
    return nil;
}

@end
