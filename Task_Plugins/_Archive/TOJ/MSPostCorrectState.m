//
//  MSPostCorrectState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved. trial.SOAMS
//

#import "MSPostCorrectState.h"
#import "MSStateSystem.h" 
#import "UtilityFunctions.h"
@implementation MSPostCorrectState

- (void)stateAction {

    [stimuli erase];
	[stimuli setFixSpot:YES]; // SHOULD be YES; sma commented for training 071411
	[[task dataDoc] putEvent:@"stimOff"]; //sma: the time screen is cleared



	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPostResponseFixPointHoldMSKey]];
	

 //   [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];

}

- (NSString *)name {

    return @"PostCorrect";
}

- (LLState *)nextState {
	

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) { ////sma commmented early in fixatino training 070411
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if  ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode=kEOTCorrect;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}

    return nil;
}

@end
