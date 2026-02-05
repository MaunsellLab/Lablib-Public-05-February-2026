//
//  SRFMBlockedState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMBlockedState.h"

@implementation SRFMBlockedState

- (void)stateAction {

	[[task dataDoc] putEvent:@"blocked"];
//	schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:SRFMAcquireMSKey]];
}

- (NSString *)name {

    return @"SRFMBlocked";
}

- (LLState *)nextState {

	if (![[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey] || 
						![fixWindow inWindowDeg:[task currentEyeDeg]]) {
		return [[task stateSystem] stateNamed:@"SRFMFixon"];
    }
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
    return nil; 
}

@end
