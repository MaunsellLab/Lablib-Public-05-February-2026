//
//  HAPosttargetState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAPosttargetState.h"
#import "UtilityFunctions.h"

@implementation HAPosttargetState

- (void)stateAction {

	[[task dataDoc] putEvent:@"postTargetTime"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HAPostintervalMSKey] + [[task defaults] integerForKey:HATooFastMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}

- (NSString *)name {

    return @"Posttarget";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:HAFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"React"];
	}
	return nil;
}

@end
