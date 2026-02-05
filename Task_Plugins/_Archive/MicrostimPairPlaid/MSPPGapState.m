//
//  MSPPGapState.m
//  Experiment
//
//  Created by John Maunsell on Fri Dec 26 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPGapState.h"
#import "UtilityFunctions.h"

@implementation MSPPGapState

- (void)stateAction;
{
	long channel;
	NSData **pSamples;
	
	[[task dataDoc] putEvent:@"gap"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPGapMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
	if (trial.stimulusType == kElectricalStimulus) {
		pSamples = [stimTrainDevice sampleData];
		for (channel = 0; channel < kMaxStim; channel++) {
			if (pSamples[channel] != nil) {
				[[task dataDoc] putEvent:@"intervalOneSamples" withData:(Ptr)[pSamples[channel] bytes]
						 lengthBytes:[pSamples[channel] length]];
//				if (trial.stimulusInterval == kFirstInterval) {
//					NSLog(@"Channel %d\n%@", channel, pSamples[channel]); 
//				}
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
	if ([[task defaults] boolForKey:MSPPFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IntervalTwo"];
	}
	return nil;
}


@end
