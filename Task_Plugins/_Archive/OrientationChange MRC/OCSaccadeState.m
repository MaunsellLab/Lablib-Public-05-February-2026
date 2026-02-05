//
//  OCSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCSaccadeState.h"
#import "OCDigitalOut.h"
#import "OCUtilities.h"

@implementation OCSaccadeState

- (void)stateAction {

	[[task dataDoc] putEvent:@"saccade"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCSaccadeTimeMSKey]];
}

- (NSString *)name {

    return @"OCSaccade";
}

- (LLState *)nextState;
{	
	[digitalOut outputEvent:0x0050 withData:0x0051];
	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (eotCode == kMyEOTBroke) {				// got here by leaving fixWindow early (from stimulate)
		if ([OCUtilities inWindow:respWindow])  {
			eotCode = kMyEOTEarlyToValid;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([OCUtilities inWindow:wrongWindow])  {
			eotCode = kMyEOTEarlyToInvalid;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([LLSystemUtil timeIsPast:expireTime]) {
			eotCode = kMyEOTBroke;
			brokeDuringStim = YES;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}
	else {
		if ([OCUtilities inWindow:respWindow])  {
			eotCode = kMyEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
		if ([OCUtilities inWindow:wrongWindow])  {
			eotCode = kMyEOTEarlyToInvalid;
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
