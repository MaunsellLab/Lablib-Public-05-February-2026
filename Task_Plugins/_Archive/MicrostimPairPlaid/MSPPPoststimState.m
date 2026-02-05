//
//  MSPPPoststimState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPPoststimState.h"
#import "UtilityFunctions.h"

@implementation MSPPPoststimState

- (void)stateAction;
{
	long channel;
	NSData **pSamples;

	[[task dataDoc] putEvent:@"postStimuli"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPPostintervalMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
	if (trial.stimulusType == kElectricalStimulus) {
		pSamples = [stimTrainDevice sampleData];
		for (channel = 0; channel < kMaxStim; channel++) {
			if (pSamples[channel] != nil) {
				[[task dataDoc] putEvent:@"intervalTwoSamples" withData:(Ptr)[pSamples[channel] bytes]
							 lengthBytes:[pSamples[channel] length]];
			}
		}
	}
}

- (NSString *)name {

    return @"Poststim";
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
		return [[task stateSystem] stateNamed:@"TargetsOn"];
	}
	return nil;
}

@end
