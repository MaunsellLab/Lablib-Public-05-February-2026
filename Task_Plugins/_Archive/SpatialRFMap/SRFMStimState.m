//
//  SRFMStimState.m
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 7/14/05.
//  Copyright 2005. All rights reserved.
//

#import "SRFMStimState.h"

@implementation SRFMStimState

- (void)stateAction {
			
	[stimuliSRFM startStimulus:[NSData dataWithBytes:&(stateSystem->stimdesc) 
						length:sizeof(SRFMstimDesc)]];
	stateSystem->stimdesc.stimIndex++;
	[[task synthDataDevice] setSpikeRateHz:60
					atTime:[LLSystemUtil getTimeS]];
}

- (NSString *)name {

    return @"SRFMVisualStim";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey] && 
						![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if (![stimuliSRFM stimulusOn] ) {
		return [[task stateSystem] stateNamed:@"SRFMInterStim"];
	}
	else return nil;
}


@end
