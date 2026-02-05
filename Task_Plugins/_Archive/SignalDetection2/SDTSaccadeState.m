//
//  SDTSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTSaccadeState.h"
#import "SDTDigitalOut.h"
#import "SDTUtilities.h"

@implementation SDTSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDTSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"SDTSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if (eotCode == kEOTBroke) {                             // got here by leaving fixWindow early
		if ([SDTUtilities inWindow:respWindow]) {
            eotCode = kEOTWrong;
 			return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"SDTEndtrial"];
		}
	}
	else {
        if ([SDTUtilities inWindow:respWindow]) {
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDTEndtrial"];
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [[task stateSystem] stateNamed:@"SDTEndtrial"];
    }
    return nil;
}

@end
