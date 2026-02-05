//
//  MSLeverTouchState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSLeverTouchState.h"

@implementation MSLeverTouchState

- (void)stateAction {

	hadLeverDown=YES;
	[[task synthDataDevice] doLeverDown];//sma:leave or not leave??
	//[[task dataDoc] putEvent:@"leverIsDown"]; //sma removed to the place the check is done and leverDown first detected  

	expireTime =  [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSAcquireMSKey]];

//	if ([[task defaults] boolForKey:MSDoSoundsKey]) {  //sma: SOUND for leverTouch, s'il vous plait
//		[[NSSound soundNamed:kFixOnSound] play];
//	}
}

- (NSString *)name {

    return @"LeverTouch";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:MSFixateKey]) { 
		return [[task stateSystem] stateNamed:@"Prestim"];
	}

	
	if ([fixWindow inWindowDeg:[task currentEyeDeg]] ) {  // && (touchingLever==YES) temporarily added, then removed 091511
		if (fixated==NO) {
			return [[task stateSystem] stateNamed:@"FixGrace"];
		}
		else {
			return [[task stateSystem] stateNamed:@"Prestim"];
		}
	}

	if (touchingLever==NO) { //used to be after expiretime; monkey made frequent On&Offs
		eotCode=kEOTIgnored; 
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	
	
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		
		if ([[task defaults] boolForKey:MSFixateKey] &&  ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
			eotCode = kEOTBroke;
			return [[task stateSystem] stateNamed:@"Endtrial"];
		}
				
				
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		return nil;
    }
}

@end
