//
//  MSSGapState.m
//  Experiment
//
//  Created by John Maunsell on Fri Dec 26 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSGapState.h"
#import "UtilityFunctions.h"

@implementation MSSGapState

- (void)stateAction;
{
	[[task dataDoc] putEvent:@"gap"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSSGapMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}

- (NSString *)name {

    return @"Gap";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:MSSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IntervalTwo"];
	}
	return nil;
}


@end
