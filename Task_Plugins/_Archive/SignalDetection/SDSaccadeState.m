//
//  SDSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDSaccadeState.h"
#import "SDDigitalOut.h"
#import "SDUtilities.h"

@implementation SDSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	[digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"SDSaccade";
}

- (LLState *)nextState;
{	
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if (eotCode == kEOTBroke) {                             // got here by leaving fixWindow early
		if ([SDUtilities inWindow:respWindow]) {
            eotCode = kEOTWrong;
 			return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"SDEndtrial"];
		}
	}
	else {
        if ([SDUtilities inWindow:respWindow]) {
            eotCode = kEOTCorrect;
            return [[task stateSystem] stateNamed:@"SDEndtrial"];
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [[task stateSystem] stateNamed:@"SDEndtrial"];
    }
    return nil;
}

@end
