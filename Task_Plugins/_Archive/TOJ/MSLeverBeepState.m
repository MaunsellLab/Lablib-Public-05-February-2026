//
//  MSLeverBeepState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSLeverBeepState.h"

@implementation MSLeverBeepState

- (void)stateAction {
	
	
//	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
//	long intervalMS = [[task defaults] integerForKey:MSIntervalMSKey];// sma:only makes beeps UNCOMMENT LATER
	//long time;
	//long myInterval=50*intervalMS;

	

    [stimuli setFixSpot:YES];
//	[[task dataDoc] putEvent:@"fixSpotOn"]; 	//smaJHRM how come it didnt exist before?
//    [[task synthDataDevice] doLeverDown];
//    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
//	expireTime = [LLSystemUtil timeFromNow:20000];
		
/*		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			for (time = 0; time < 20; time ++) {
				if (myInterval <= 150 + 100 * time) {
				//	[sounds[time] play];
				//	[[NSSound soundNamed:kStimOffSound] play];

					break;
				}
			}
			if (time > 300) {
			//	[sounds[time] play];
			//	[[NSSound soundNamed:kStimOffSound] play];

			}
		}
		
	*/
		
	if ([[task defaults] boolForKey:MSDoSoundsKey]) {
		
		if (!touchingLever)   {
				[[NSSound soundNamed:kStimOffSound] play];
		}
	}

	
	
	}



- (NSString *)name {

    return @"LeverBeep";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
//	if ((![[task defaults] boolForKey:MSFixateKey]) && (![[task defaults] boolForKey:MSLeverRequiredKey])) { 
//		return [[task stateSystem] stateNamed:@"Prestim"];
//    }
//	else if ( [[task defaults] boolForKey:MSFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]] )  { 
//		return [[task stateSystem] stateNamed:@"FixGrace"];
//	}	
	else if ([[task defaults] boolForKey:MSLeverRequiredKey]  && touchingLever)  { 
			
        eotCode = kEOTIgnored;		
		return [[task stateSystem] stateNamed:@"Endtrial"];
    }

	/* JHRM: A state should generally never return a pointer to itself.  Just return nil to check the transition
     list again on the next pass.  Moreover, if the conditions in the next "else if" are true, you will never get past
     this state.
     */
//	else if ([[task defaults] boolForKey:MSLeverRequiredKey]  && !touchingLever)  { 
//		
//        //eotCode = kEOTIgnored;		
//		return [[task stateSystem] stateNamed:@"LeverBeep"];
//    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		return nil;
    }
}

@end
