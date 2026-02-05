//
//  MSIntervalTwoState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSIntervalTwoState.h"
#import "UtilityFunctions.h"
//#import "MSStimuli.h"

@implementation MSIntervalTwoState

- (void)stateAction;
{
	//long time;
	float normalizedValue, stimulusValue;
	long newExpireTime;

//	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	//long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];

    long originalExpireTime= [[task defaults] integerForKey:MSSecondPairOnDurMSKey];
	long maxJitterMS= [[task defaults] integerForKey:MSMaxSecondPairOnJitterMSKey];
   
	newExpireTime= originalExpireTime + rand() % (maxJitterMS+1);
	NSLog(@"newExpireTime is %d", newExpireTime);
expireTime = [LLSystemUtil timeFromNow: newExpireTime];
	
	//expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSSecondPairOnDurMSKey]];
    
	stimulusValue = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue : 0; //sma: Amy-specific
	[stimuli setStimuli:0 whichTilt:trial.whichTilt toState:YES];	
	[stimuli setStimuli:1 whichTilt:trial.whichTilt toState:YES];	
	[stimuli drawStimuli];
	
	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
	[[task dataDoc] putEvent:@"intervalTwo"];  
	//[stimuli setFixSpot:NO];// 071411 sma added temp..

	
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
/*	
	if ([[task defaults] boolForKey:MSDoSoundsKey]) {
		for (time = 0; time < 4; time++) {
			if (intervalMS <= 150 + 100 * time) {
				[sounds[time] play];
				break;
			}
		}
		if (time > 3) {
			[sounds[time] play];
		}
	}
	
*/	
	
}

- (NSString *)name {

    return @"IntervalTwo";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		brokeDuringStim = (trial.stimulusInterval == kSecondInterval);
		NSLog(@"Broke during 2nd stim ON");
		return [[task stateSystem] stateNamed:@"Endtrial"];

	}
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) {
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		eotCode =kEOTLeverBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
		//return [[task stateSystem] stateNamed:@"LeverResp1"];
	}
	
	if ([LLSystemUtil timeIsPast:expireTime]) {
		//eotCode=kEOTCorrect;
		//eotCode= kEOTLeverNotReleased;
		//return [[task stateSystem] stateNamed:@"Endtrial"];
		return [[task stateSystem] stateNamed:@"LeverResp1"];
	}
	return nil;
}


@end
