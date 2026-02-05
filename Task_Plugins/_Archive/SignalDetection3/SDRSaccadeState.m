//
//  SDRSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRSaccadeState.h"
#import "SDRDigitalOut.h"
#import "SDRUtilities.h"

@implementation SDRSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"SDRSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if (eotCode == kEOTBroke) {                             // got here by leaving fixWindow early
		if ([SDRUtilities inWindow:respWindow]) {
            eotCode = kEOTWrong;
 			return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"SDREndtrial"];
		}
	}
	else {
        if ([SDRUtilities inWindow:respWindow]) {
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDREndtrial"];
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];
    }
    return nil;
}

@end
