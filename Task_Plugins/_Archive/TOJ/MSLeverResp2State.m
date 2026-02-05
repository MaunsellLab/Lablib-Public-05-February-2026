//
//  MSLeverResp2Sate.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSLeverResp2State.h" 
#import "UtilityFunctions.h"
@implementation MSLeverResp2State

- (void)stateAction {

	long time;
	float stimulusValue, normalizedValue;
	NSColor *colorGreen; 
	NSColor *colorDimGreen;
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	long intervalMS = [[task defaults] integerForKey:MSPostintervalMSKey];
	expireTime = (double)[LLSystemUtil timeFromNow:[[task defaults] floatForKey:MSLeverTarget2DurMSKey]];

	stimulusValue = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue : 0;//sma:Amy-specific
		
	float colorGreenFloat=[[task defaults] floatForKey:MSStimColGreenFractKey];
	float colorDimGreenFloat=[[task defaults] floatForKey:MSStimColDimGreenFractKey];

	colorGreen         = [NSColor colorWithCalibratedRed: 0 green: colorGreenFloat blue: 0 alpha:1.0];
	colorDimGreen      = [NSColor colorWithCalibratedRed: 0 green: colorDimGreenFloat blue: 0 alpha:1.0];

	[stimuli setStimuli: (1 - trial.leverMatchLong) whichTilt:trial.whichTilt toColor:colorGreen]; 
	[stimuli setStimuli: trial.leverMatchLong       whichTilt:trial.whichTilt toColor:colorDimGreen]; 
	
	[stimuli setStimuli:0 whichTilt:trial.whichTilt  toState:YES];  
	[stimuli setStimuli:1 whichTilt:trial.whichTilt  toState:YES]; 
	[stimuli drawStimuli];
	
	[[task dataDoc] putEvent:@"greenStimTwoOn"];
	eraseFP= NO;
	
	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
	[[task dataDoc] putEvent:@"leverResp2" withData:&trial.leverMatchLong];	
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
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

    // Here we instruct the fake monkey.  If we're here, presumably the monkey has decided to pick the second interval, 
    // but we allow for a small lapse rate.
    
    if ((rand() % 100) > 2) {
        [[task synthDataDevice] doLeverUp];
    }
}

- (NSString *)name {

    return @"MSLeverResp2";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if (![[task defaults] boolForKey:MSLeverRequiredKey]) { //sma added on 110211 so that if i need to make the leverNonRequired, its caught here and eotCode is ignored
		eotCode =kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	/*  // for initial non-match training, fixation maintenance is not required while the green stim is on
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
			brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
			return [[task stateSystem] stateNamed:@"LeverRelWindow"];
	}
	*/
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) { //released the lever, smart monkey
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		//eotCode =kEOTCorrect;
		leverisDownFlag= NO;
		return [[task stateSystem] stateNamed:@"PostCorrect"];
	}
	
	if ([LLSystemUtil timeIsPast:expireTime]) {
	//	NSDate *now = [[NSDate alloc] init];
	//	NSLog([now descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil]);
	//	[[task dataDoc] putEvent:@"leverIsDown"]; sma commented too confusing
		eotCode = kEOTFailed; //monkey should have released lever, did not, Failed to release, 
		return [[task stateSystem] stateNamed:@"Endtrial"]; 
	}
	
    return nil;
}

@end
