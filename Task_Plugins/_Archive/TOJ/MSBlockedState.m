//
//  MSBlockedState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSBlockedState.h"

@implementation MSBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	//sma: the expireTime is time given to monkey to get out of the fixation (his eye shouldnt be in FP now)
	//sma: consider a beep or sth for re-inforcement/breaking the loop
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSAcquireMSKey]];
}

- (NSString *)name {

    return @"Blocked";
}

- (LLState *)nextState {
 if (![[task defaults] boolForKey:MSFixateKey] || ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"Fixon"];
    }
	if ([[task defaults] boolForKey:MSLeverRequiredKey]  && touchingLever && (hadLeverDown==NO) && (leverisDownFlag==NO))  { 
		[[task dataDoc] putEvent:@"leverIsDown"]; 
		 leverisDownFlag=YES;
	}
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil; 
}

@end
