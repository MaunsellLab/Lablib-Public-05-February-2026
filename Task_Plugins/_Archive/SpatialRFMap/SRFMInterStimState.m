//
//  SRFMInterStimState.m
//  SpatialRFMap
//
//  Created by Joonyeol Lee on 7/21/05.
//  Copyright 2005 __MyCompanyName__. All rights reserved.
//

#import "SRFMInterStimState.h"


@implementation SRFMInterStimState

- (void)stateAction {
	
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:SRFMInterIntervalMSKey]];
	
	[[task synthDataDevice] setSpikeRateHz:10
					atTime:[LLSystemUtil getTimeS]];
	
}

- (NSString *)name {

    return @"SRFMInterStim";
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
	if ([LLSystemUtil timeIsPast:expireTime]) {
		if (stateSystem->stimdesc.stimIndex < stateSystem->stimdesc.stimNum){
			return [[task stateSystem] stateNamed:@"SRFMVisualStim"];
		}
		else{
			eotCode = kEOTCorrect;
			return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
		}
	}
	else return nil;
}

@end