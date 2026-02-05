//
//  MSFixateState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSFixateState.h"

@implementation MSFixateState

- (void)stateAction {
	
	fixated=YES;
	
	if ([[task defaults] boolForKey:MSFixateKey]) {				// fixation required && fixated
		[[task dataDoc] putEvent:@"fixate"];  
		if ([[task defaults] boolForKey:MSDoSoundsKey]) {
			[[NSSound soundNamed:kFixateSound] play];
		}
	}
	
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSLeverAcquireMSKey]];

//    [[task synthDataDevice] doLeverDown];//sma:leave or not leave??
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint((rand() % 5000) / 10000.0 - 0.25, (rand() % 5000) / 10000.0 - 0.25)];

}

- (NSString *)name {

    return @"Fixate";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	if (![[task defaults] boolForKey:MSLeverRequiredKey]) { 
		return [[task stateSystem] stateNamed:@"Prestim"];
    }
	
	else if (touchingLever) { 
		if (hadLeverDown==NO) {
			[[task dataDoc] putEvent:@"leverIsDown"]; //sma: putEvent is done immediately now instead of in leverTouchState
			leverisDownFlag=YES;
			return [[task stateSystem] stateNamed:@"LeverTouch"];
		} 
		else {
			return [[task stateSystem] stateNamed:@"Prestim"];
		}
	}	
	
	else if ((hadLeverDown==YES) && (!touchingLever)) { 
		//sma:How on earth did we get to here? Je m'explique: the monkey was holding the lever, went to MSLeverTouch,!fixated, 
		//returned to MSFixate again, the lever was not held. it previously was b/c it wnet to MSLeverTouch; thus LEVER BREAK/EARLY RELEASE
		[[task dataDoc] putEvent:@"leverIsUp"]; 
		eotCode = kEOTIgnored; 
		return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	
	else if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}

	else if ([LLSystemUtil timeIsPast:expireTime]) {
		//eotCode = kEOTIgnored;
		//ignoresLever=YES;
		return [[task stateSystem] stateNamed:@"LeverBeep"];
	}
	else {
		return nil;
    }
}


@end
