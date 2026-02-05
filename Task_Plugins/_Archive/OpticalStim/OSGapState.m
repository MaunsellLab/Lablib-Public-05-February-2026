//
//  OSGapState.m
//  Experiment
//
//  Created by John Maunsell on Fri Dec 26 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OSGapState.h"
#import "UtilityFunctions.h"

@implementation OSGapState

- (void)stateAction;
{
	NSData **pSamples;

	[[task dataDoc] putEvent:@"gap"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OSGapMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
	if (trial.stimulusType == kElectricalStimulus || trial.stimulusType == kOpticalStimulus) {
		if ((pSamples = [stimTrainDevice sampleData]) != nil) {
			if (pSamples[0] != nil) {
				[[task dataDoc] putEvent:@"intervalOneSamples" withData:(Ptr)[pSamples[0] bytes]
							 lengthBytes:[pSamples[0] length]];
				NSLog(@"Got intervalOneSamples");
			}
		}
	}
}

- (NSString *)name {

    return @"Gap";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([[task defaults] boolForKey:OSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IntervalTwo"];
	}
	return nil;
}


@end
