//
//  MSIntervalOneState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved. trial.SOAMS
//

#import "MSIntervalOneState.h"
#import "MSStateSystem.h" 
#import "UtilityFunctions.h"
@implementation MSIntervalOneState

- (void)stateAction {

//	long time;

	float stimulusValue, normalizedValue;
	long lValue;
	NSColor *colorWhite;
	NSColor *colorDimBackGround; 
	

	//NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
//	long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];// sma:only makes beeps UNCOMMENT LATER
   
	expireTime = [LLSystemUtil timeFromNow:abs(trial.SOAMS)]; //sma commented out 0n 022510
	stimulusValue = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue : 0;
	//sma writes a C brush-up for himself:
	//EQUAL TO: if (trial.stimulusInterval == kFirstInterval), THEN stimulusValue  = trial.stimulusValue
	//	ELSE stimulusValue = 0
	// NSLog(@"trial.SOAMS checking on 25 Nov08 is equal to %d", trial.SOAMS);
	
	if (trial.SOAMS > 0) {
		trial.tiltAnglePairFirstLong=0; //the tilt angle pair would come first (+Pi/2 pair comes second)
	}
	else if (trial.SOAMS < 0) {
		trial.tiltAnglePairFirstLong=1; //the tilt angle pair would come second
	}
	
	else { //trial.SOAMS = 0
	    trial.tiltAnglePairFirstLong= rand() % 2; 
	}
	
	lValue= trial.tiltAnglePairFirstLong;
	[[task dataDoc] putEvent:@"tiltPair"  withData:&lValue];
	/*
	if ([[task defaults] boolForKey:MSRandomFirstMatchOrSecondNonMatchKey]) {
		if (trial.randomFirstMatchOrSecondNonMatchLong==0) {
			trial.tiltAnglePairFirstLong=0;
	    }
		else { 
			trial.tiltAnglePairFirstLong=1;
		}
	}
	*/
			
	float colorWhiteFloat=[[task defaults] floatForKey:MSStimColWhiteFractKey];
	float colorDimBackGroundFloat=[[task defaults] floatForKey:MSStimColDimBackGroundFractKey];

	colorWhite         = [NSColor colorWithCalibratedRed: colorWhiteFloat green: colorWhiteFloat blue: colorWhiteFloat alpha:1.0];
	colorDimBackGround = [NSColor colorWithCalibratedRed: colorDimBackGroundFloat green: colorDimBackGroundFloat blue: colorDimBackGroundFloat alpha:1.0];
   
	    
	
	[stimuli setStimuli:trial.tiltAnglePairFirstLong  whichTilt:trial.whichTilt toColor:colorWhite];
	[stimuli setStimuli: (1-trial.tiltAnglePairFirstLong)  whichTilt: trial.whichTilt toColor:colorDimBackGround];

	[stimuli setStimuli: trial.tiltAnglePairFirstLong  whichTilt: trial.whichTilt toState:YES]; 
	[stimuli setStimuli: (1-trial.tiltAnglePairFirstLong)  whichTilt: trial.whichTilt toState:YES]; 
	
	
	[stimuli setStimuli: 0  whichTilt: (1-trial.whichTilt) toState:NO];
	[stimuli setStimuli: 1  whichTilt: (1-trial.whichTilt) toState:NO]; 
	//[stimuli drawStimuli];


	if (trial.SOAMS==0) {
      [stimuli drawZeroSOA];
	}	
	else {
       [stimuli frameDrawStimuli];
	}	

	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
	[[task dataDoc] putEvent:@"intervalOne"];  
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
//allowing sounds to be presented when stim 1 is presented
//	if ([[task defaults] boolForKey:MSDoSoundsKey]) 
	
/*	
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			for (time = 0; time < 4; time ++) {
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

    return @"IntervalOne";
}

- (LLState *)nextState {
	
//	return [[task stateSystem] stateNamed:@"IntervalTwo"];

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) {
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		eotCode =kEOTLeverBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
			
	if  ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"IntervalTwo"];
	}

    return nil;
}

@end
