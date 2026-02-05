//
//  MSFixonState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSFixonState.h"

@implementation MSFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixSpotOn"]; 	//smaJHRM how come it didnt exist before?
    [[task synthDataDevice] doLeverDown];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSAcquireMSKey]];
	if ([[task defaults] boolForKey:MSDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"Fixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ((![[task defaults] boolForKey:MSFixateKey]) && (![[task defaults] boolForKey:MSLeverRequiredKey])) { 
		return [[task stateSystem] stateNamed:@"Prestim"];
    }
	else if ( [[task defaults] boolForKey:MSFixateKey] && [fixWindow inWindowDeg:[task currentEyeDeg]] )  { 
		return [[task stateSystem] stateNamed:@"FixGrace"];
	}	
	else if ([[task defaults] boolForKey:MSLeverRequiredKey]  && touchingLever)  { 
		
		if 	((hadLeverDown==NO) && (leverisDownFlag==NO)  )  { 
			[[task dataDoc] putEvent:@"leverIsDown"]; 
			leverisDownFlag= YES;
		}
		 
		return [[task stateSystem] stateNamed:@"LeverTouch"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		return nil;
    }
}

@end
