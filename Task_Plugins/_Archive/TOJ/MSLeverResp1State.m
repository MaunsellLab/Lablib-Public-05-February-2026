//
//  MSLeverResp1State.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSLeverResp1State.h" 
#import "UtilityFunctions.h"
//#define kMidGray 0.0 //sma added
@implementation MSLeverResp1State

- (void)stateAction {

	long time;
	float stimulusValue, normalizedValue;
	NSColor *colorGreen;
	NSColor *colorWhite;
	NSColor *colorDimGreen; 
	NSColor *colorDimBackGround; 
	NSColor *colorGray;
	
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];
	//[stimuli setFixSpot:NO]; // SHOULD be YES; sma commented for training 071411
	
//	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSLeverTarget1DurMSKey]]; 
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSLeverTooFastMSKey]];// making sure there is NOT a lever release faster than an RT would require
  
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

	
	if (trial.tiltAnglePairFirstLong==kTiltAngleFirst) {
	//	[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorDimGreen]; ;//temporarily commented on 10/27/08 for training purposes and added the following line
		[stimuli setStimuli:(trial.leverMatchLong) whichTilt:trial.whichTilt toColor:colorGreen];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorWhite];
	}
	else {
		[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorWhite];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorGreen];
	}
	/*
	if (trial.randomFirstMatchOrSecondNonMatchLong==0) {
		[stimuli setStimuli:(trial.leverMatchLong) whichTilt:trial.whichTilt toColor:colorGreen];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorWhite];
	}
	
	if (trial.randomFirstMatchOrSecondNonMatchLong==1) {
		[stimuli setStimuli:trial.leverMatchLong  whichTilt:trial.whichTilt toColor:colorWhite];
		[stimuli setStimuli:(1-trial.leverMatchLong)  whichTilt:trial.whichTilt toColor:colorGreen];
	}
	*/
	
	[stimuli setStimuli:0  whichTilt:trial.whichTilt toState:YES];
	[stimuli setStimuli:1 whichTilt:trial.whichTilt  toState:YES]; //if changed to NO, (ie what i used initially for training on this paradigm) only one pair (the green one) will be shown for lever resp stimulus 
	[stimuli drawStimuli];
	[[task dataDoc] putEvent:@"greenStimOneOn"];
	
	normalizedValue = stimulusValue / [[task defaults] floatForKey:MSMaxContrastKey];
//	[[task dataDoc] putEvent:@"intervalOne" withData:&stimulusValue];	//this is like fixGrace no putEvent needed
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
}

- (NSString *)name {

    return @"LeverResp1";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	 //IGNORE sma: fixation break is OK now, since this period i only ~ 300 ms (tooFast+ nextState) during which he should release lever; this added since there were fix breaks right around loever release, and was done as suggested by JHRM
	
	if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
	//	brokeDuringStim = (trial.stimulusInterval == kFirstInterval);
		NSLog(@"BREAKS HERE IN LEVER RESP1");
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) { //he should have not released lever so early, less than required RT
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		leverisDownFlag= NO;
		eotCode =kEOTLeverBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}

	
	if ([LLSystemUtil timeIsPast:expireTime]) {
		//eotCode= kEOTCorrect;
		  //return [[task stateSystem] stateNamed:@"Endtrial"];
		return [[task stateSystem] stateNamed:@"MSAfterLeverResp1"]; //at least he has waited for average RT and not released, REGARDLESS of whether he should have released or not
	//    return [[task stateSystem] stateNamed:@"LeverRelWindow"];
	}
		
	return nil;
}

@end


/*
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
	
	if ([[task defaults] boolForKey:MSLeverRequiredKey] && !touchingLever) { //monkey released lever
		if (trial.leverMatchLong==kLeverMatch) {   //match trial: should have released; smart monkey!
			eotCode = kEOTCorrect;
			return [[task stateSystem] stateNamed:@"Poststim"];
		}
		else {
			eotCode = kEOTLeverBroke;  //non-match trial: should have held the lever
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
	}

	
	if ([LLSystemUtil timeIsPast:expireTime]) {
	   if (trial.leverMatchLong==kLeverMatch) {
			eotCode = kEOTWrong/Failed????;//monkey should have released lever, did not
			return [[task stateSystem] stateNamed:@"Endtrial"]; 
	  }
	  else {
		expireDate = [NSDate dateWithTimeIntervalSinceNow:1.777]; //John Hendrey added to do timing measurements
		NSLog(@"Now:%f Wait: %f %@ %@",[LLSystemUtil getTimeS],[LLSystemUtil timeFromNow:1777],[[NSDate date] descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil], [expireDate descriptionWithCalendarFormat:@"%H:%M:%S:%F" timeZone:nil locale:nil] ); //John Hendrey added to do timing measurements
	    return [[task stateSystem] stateNamed:@"LeverResp2"]; 
	  }
	}
	 
    return nil;
}

- (NSDate *)expireDate
{
return expireDate;
}

*/


