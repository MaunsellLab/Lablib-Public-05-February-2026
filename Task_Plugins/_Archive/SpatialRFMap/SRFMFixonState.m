//
//  SRFMFixonState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMFixonState.h"

@implementation SRFMFixonState

- (void)stateAction;
{
    [stimuliSRFM drawFixSpot];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:SRFMAcquireMSKey]];
	if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"SRFMFixon";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	if (![[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoFixateKey]) {
		return [[task stateSystem] stateNamed:@"SRFMPreStim"];
    }
	else if ([fixWindow inWindowDeg:[task currentEyeDeg]])  {
		return [[task stateSystem] stateNamed:@"SRFMPreStim"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SRFMEndtrial"];
	}
	else {
		return nil;
    }
}

@end
