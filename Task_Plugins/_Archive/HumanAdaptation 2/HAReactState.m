//
//  HAReactState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAReactState.h"


@implementation HAReactState

- (void)stateAction {
	
	intervalStop = NO;
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HARespTimeMSKey] -
                    [[task defaults] integerForKey:HATooFastMSKey]];
}

- (NSString *)name {

    return @"React";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {							// switched to idle
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
/*	
	if ([[task defaults] boolForKey:HAFixateKey] && ![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		eotCode = kEOTBroke;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
*/
	else if ([[task defaults] boolForKey:HALeverKey] && [stimuli responseButtonDown])  {
		eotCode = kEOTCorrect;
		intervalStop = YES;
		//NSLog(@"CORRECT");
		return [[task stateSystem] stateNamed:@"Endtrial"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = ([[task defaults] boolForKey:HALeverKey]) ? kEOTFailed : kEOTCorrect;
		//NSLog(@"FAILED");
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
    return nil;
}

@end
