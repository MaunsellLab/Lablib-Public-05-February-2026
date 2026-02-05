//
//  MSAfterLeverResp1State.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSAfterLeverResp1State.h" 
#import "UtilityFunctions.h"
//#define kMidGray  0.0 //sma added
@implementation MSAfterLeverResp1State // Having reached here means that the monkey did not make a premature lever release 

- (void)stateAction {

	//long time;
	float stimulusValue, normalizedValue;
	NSColor *colorGreen;
	NSColor *colorWhite;
	NSColor *colorDimGreen; 
	NSColor *colorDimBackGround; 
	NSColor *colorGray;
	
	//[stimuli setFixSpot:NO];//for training only

	//long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];
	
	// Here we instruct the fake monkey to respond, using appropriate psychophysics.
	double prob100, alpha, beta, factor;
	 long newExpireTime;
	 long originalFirstGreenOnDurMS = [[task defaults] integerForKey:MSLeverTarget1DurMSKey];
	 long maxJitterMS = [[task defaults] integerForKey:MSMaxFirstGreenOnJitterMSKey];
	 long leverTooFastMS = [[task defaults] integerForKey:MSLeverTooFastMSKey];
	 newExpireTime= originalFirstGreenOnDurMS +( rand() % (maxJitterMS+1)) - leverTooFastMS;
	 NSLog(@"Lever Match %ld; First Green ON is %ld", trial.leverMatchLong, newExpireTime);
	 expireTime = [LLSystemUtil timeFromNow: newExpireTime];
		
	//expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSLeverTarget1DurMSKey] - 
	//				[[task defaults] integerForKey:MSLeverTooFastMSKey]];
	
	alpha= 100; //was 10.0
	beta = 2.0;
	prob100 = (trial.SOAMS == 0) ? 50 : 100.0 - 50.0 * exp(-exp(log(abs(trial.SOAMS) / alpha) * beta));
	factor = ((rand() % 100) < prob100) ? 1 : -1;              // 1: hit -1:miss
//	NSLog(@"prob100 is %f, factor is %f,trial.stimulusValue is %2.2f, trial.SOAMS is %d ", prob100, factor, trial.stimulusValue,trial.SOAMS);
  //  [[task synthDataDevice] setEyeTargetOn:
	//		NSMakePoint(factor * trial.respAziDeg, factor * trial.respEleDeg)];
	
/* JHRM:
 The following code looks wrong.  trial.leverMatchLong should assume only 1 or 0, and factor assumes 1 and -1.
 I've changed this do to what I think you wanted.  The synthetic lever is down, so I'm not sure why we ever
 ask for it to go down here.
 */
//  	if (trial.leverMatchLong == 1) { //match trial
//		if (factor == 1) {
//			[[task synthDataDevice] doLeverUp];
//		}
//		else {
//			[[task synthDataDevice] doLeverDown];
//		}
//	}	
//    
//	if (trial.leverMatchLong == -1) { //non-match trial
//		if (factor == 1) {
//			[[task synthDataDevice] doLeverDown];
//		}
//		else {
//			[[task synthDataDevice] doLeverUp];
//		}
//        
//	}	
//  
	if (trial.leverMatchLong == kLeverMatch) { //match trial -- we need to respond here (if it's a hit)
		if (factor == 1) {
			[[task synthDataDevice] doLeverUp];
		}
	}	
	
	
	//NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	stimulusValue = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue : 0;//sma:amy-specific
	
	float colorGreenFloat=[[task defaults] floatForKey:MSStimColGreenFractKey];
	float colorDimGreenFloat=[[task defaults] floatForKey:MSStimColDimGreenFractKey];
	float colorWhiteFloat=[[task defaults] floatForKey:MSStimColWhiteFractKey];
	float colorDimBackGroundFloat=[[task defaults] floatForKey:MSStimColDimBackGroundFractKey];
	float colorGrayBackGroundFloat= [[task defaults] floatForKey:MSGrayBackGroundFractKey]; //sma added for changing the background color to black

	
	
	colorWhite         = [NSColor colorWithCalibratedRed: colorWhiteFloat green: colorWhiteFloat blue:colorWhiteFloat alpha:1.0];
	colorGreen         = [NSColor colorWithCalibratedRed: 0 green: colorGreenFloat blue: 0 alpha:1.0];
	colorDimGreen      = [NSColor colorWithCalibratedRed: 0 green: colorDimGreenFloat blue: 0 alpha:1.0];
	colorDimBackGround = [NSColor colorWithCalibratedRed: colorDimBackGroundFloat green: colorDimBackGroundFloat blue: colorDimBackGroundFloat alpha:1.0];
	colorGray		   = [NSColor colorWithCalibratedRed: colorGrayBackGroundFloat green:colorGrayBackGroundFloat  blue: colorGrayBackGroundFloat alpha:1.0];
	
	//NSLog(@"SOA regardless of correct/incorrect is %d", trial.SOAMS);
	
	
	if (trial.tiltAnglePairFirstLong==kTiltAngleFirst) {
	//	[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorDimGreen];//temporarily commented on 10/27/08 for training purposes and added the following line
		[stimuli setStimuli:(trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorGreen];
		[stimuli setStimuli:(1-trial.leverMatchLong) whichTilt:trial.whichTilt toColor:colorDimBackGround];

	}
	else {
		[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorWhite];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorDimGreen];
	}
	[stimuli setStimuli:0  whichTilt:trial.whichTilt toState:YES];
	[stimuli setStimuli:1 whichTilt:trial.whichTilt  toState:YES]; //if changed to NO, (ie what i used initially for training on this paradigm) only one pair (the green one) will be shown for lever resp stimulus 
    eraseFP=NO;
	[stimuli drawStimuli];
	
	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
	[[task dataDoc] putEvent:@"afterLeverResp1" withData:&trial.leverMatchLong];	
	

    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	//eraseFP=YES;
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

    return @"MSAfterLeverResp1"; 
}


- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
//	if (trial.leverMatchLong==kLeverMatch) { //might make him confused in early days on non-match training;afterwards uncomment
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {  ////during fixation traning 070411
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
//	}
	
	
	if ((![[task defaults] boolForKey:MSLeverRequiredKey]) && (trial.leverMatchLong==kLeverMatch)) { //sma added on 110211 so that if i need to make the leverNonRequired, its caught here and eotCode is ignored
		eotCode =kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) { //monkey released lever
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		if (trial.leverMatchLong==kLeverMatch) {   //match trial: should have released, he did release; smart monkey!
			//eotCode = kEOTCorrect;
			leverisDownFlag= NO;
			return [[task stateSystem] stateNamed:@"PostCorrect"];
		}
		else {
			eotCode = kEOTLeverEarly;// non-match: should have held the lever, he released; dumb monkey!
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}

	
	if ([LLSystemUtil timeIsPast:expireTime]) {
		//[[task dataDoc] putEvent:@"leverIsDown"]; //sma commented makes it too confusing
		if (trial.leverMatchLong==kLeverMatch) {
			eotCode =  kEOTLeverNotReleased;// monkey should have released lever, did not; dumb monkey!
			return [[task stateSystem] stateNamed:@"Endtrial"]; 
		}
	  else {
	//	expireDate = [NSDate dateWithTimeIntervalSinceNow:1.777]; //John Hendrey added to do timing measurements
	//	NSLog(@"Now:%f Wait: %f %@ %@",[LLSystemUtil getTimeS],[LLSystemUtil timeFromNow:1777],[[NSDate date] descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil], [expireDate descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil] ); //John Hendrey added to do timing measurements
	    return [[task stateSystem] stateNamed:@"MSLeverResp2"]; 
	  }
	}
	 
    return nil;
}



@end
