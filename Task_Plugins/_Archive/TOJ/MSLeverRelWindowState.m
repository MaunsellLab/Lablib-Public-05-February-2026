//
//  MSLeverRelwindowState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//
//Hello World

#import "MSLeverRelWindowState.h" 
#import "UtilityFunctions.h"
@implementation MSLeverRelWindowState // Having reached here means that the monkey did not make a premature lever release (It comes here after the TooFastState)

- (void)stateAction {

//	long time;
	float stimulusValue, normalizedValue;
	NSColor *colorGreen;
	NSColor *colorWhite;
	NSColor *colorDimGreen; 
	NSColor *colorDimBackGround; 

//	long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];
	
	// Here we instruct the fake monkey to respond, using appropriate psychophysics.
	double prob100, alpha, beta, factor;
		
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSLeverReleaseTimeWindowMSKey]] ;
				//	- [[task defaults] integerForKey:MSLeverTooFastMSKey]];
	//NSLog(@"expireTime dans cette situation c'est egale a %d",expireTime );	
		
	alpha= 100; //was 10.0
	beta = 2.0;
	prob100 = (trial.SOAMS==0) ? 50 : 100.0 - 50.0 * exp(-exp(log(abs(trial.SOAMS) / alpha) * beta));
	factor = ((rand() % 100) < prob100) ? 1 : -1;
//	NSLog(@"prob100 is %f, factor is %f,trial.stimulusValue is %2.2f, trial.SOAMS is %d ", prob100, factor, trial.stimulusValue,trial.SOAMS);
  //  [[task synthDataDevice] setEyeTargetOn:
	//		NSMakePoint(factor * trial.respAziDeg, factor * trial.respEleDeg)];
	

	if (trial.leverMatchLong == 1) { //match trial
		if (factor == 1) {
			[[task synthDataDevice] doLeverUp];
		}
		else {
			[[task synthDataDevice] doLeverDown];
		}
	}	
		
	if (trial.leverMatchLong == -1) { //non-match trial
		if (factor == 1) {
			[[task synthDataDevice] doLeverDown];
		}
		else {
			[[task synthDataDevice] doLeverUp];
		}

	}	
	
//	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	stimulusValue = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue : 0;//sma:amy-specific
	
	float colorGreenFloat=[[task defaults] floatForKey:MSStimColGreenFractKey];
	float colorDimGreenFloat=[[task defaults] floatForKey:MSStimColDimGreenFractKey];
	float colorWhiteFloat=[[task defaults] floatForKey:MSStimColWhiteFractKey];
	float colorDimBackGroundFloat=[[task defaults] floatForKey:MSStimColDimBackGroundFractKey];
	
	

	colorWhite         = [NSColor colorWithCalibratedRed: colorWhiteFloat green: colorWhiteFloat blue:colorWhiteFloat alpha:1.0];
	colorGreen         = [NSColor colorWithCalibratedRed: 0 green: colorGreenFloat blue: 0 alpha:1.0];
	colorDimGreen      = [NSColor colorWithCalibratedRed: 0 green: colorDimGreenFloat blue: 0 alpha:1.0];
	colorDimBackGround = [NSColor colorWithCalibratedRed: colorDimBackGroundFloat green: colorDimBackGroundFloat blue: colorDimBackGroundFloat alpha:1.0];
	
	if (trial.tiltAnglePairFirstLong==kTiltAngleFirst) {
		[stimuli setStimuli:(trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorGreen];
		[stimuli setStimuli:(1-trial.leverMatchLong) whichTilt:trial.whichTilt toColor:colorDimBackGround];

	}
	else {
		[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorWhite];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorDimGreen];
	}
	[stimuli setStimuli:0  whichTilt:trial.whichTilt toState:YES];
	[stimuli setStimuli:1 whichTilt:trial.whichTilt  toState:YES]; 
	[stimuli drawStimuli];
	
		
	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
	[[task dataDoc] putEvent:@"leverRelWindow" withData:&trial.leverMatchLong];	

    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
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

    return @"LeverRelWindow"; 
}


- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	/*
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	*/
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) { //monkey released lever less than MSLeverReleaseTimeWindowMS after fixation break 
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		if (trial.leverMatchLong==kLeverMatch) {   //match trial: should have released, he did release; smart monkey!
			eotCode = kEOTCorrect;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	//	else {
	//		eotCode = kEOTLeverEarly;// non-match: should have held the lever, he released; dumb monkey!
	//		return [[task stateSystem] stateNamed:@"Endtrial"];
	//	}
	}

	
	if ([LLSystemUtil timeIsPast:expireTime]) {
	//	[[task dataDoc] putEvent:@"leverIsDown"]; 
		if (trial.leverMatchLong==kLeverMatch) {
		//	eotCode =  kEOTLeverNotReleased;// monkey should have released lever, did not; dumb monkey!
			eotCode=kEOTBroke; //the monkey has eyes out of fixation point, and not released lever in the allowed time
			return [[task stateSystem] stateNamed:@"Endtrial"]; 
		}
	  else {
	//	expireDate = [NSDate dateWithTimeIntervalSinceNow:1.777]; //John Hendrey added to do timing measurements
	//	NSLog(@"Now:%f Wait: %f %@ %@",[LLSystemUtil getTimeS],[LLSystemUtil timeFromNow:1777],[[NSDate date] descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil], [expireDate descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil] ); //John Hendrey added to do timing measurements
	//    return [[task stateSystem] stateNamed:@"LeverResp2"]; 
	  }
	}
	 
    return nil;
}



@end
