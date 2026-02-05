//
//  OSPoststimState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OSPoststimState.h"
#import "UtilityFunctions.h"

@implementation OSPoststimState

- (void)stateAction
{
	NSData **pSamples;
		
	[[task dataDoc] putEvent:@"postStimuli"];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OSPostintervalMSKey]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
	if (trial.stimulusType == kElectricalStimulus || trial.stimulusType == kOpticalStimulus) {
		if ((pSamples = [stimTrainDevice sampleData]) != nil) {
			if (pSamples[0] != nil) {
				[[task dataDoc] putEvent:@"intervalTwoSamples" withData:(Ptr)[pSamples[0] bytes]
							lengthBytes:[pSamples[0] length]];
				NSLog(@"Got intervalTwoSamples");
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
	if ([[task defaults] boolForKey:OSFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"TargetsOn"];
	}
	return nil;
}

@end
