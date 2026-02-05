//
//  SDFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDFixonState.h"
#import "SDDigitalOut.h"
#import "SDUtilities.h"

@implementation SDFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDAcquireMSKey]];
	if ([[task defaults] boolForKey:SDDoSoundsKey]) {
        [[NSSound soundNamed:kFixOnSound] setVolume:0.3]; // settinf volume
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"SDFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	if (![[task defaults] boolForKey:SDFixateKey] && keyCode > -1) {
		return [[task stateSystem] stateNamed:@"SDFixGrace"];
    }
	if ([[task defaults] boolForKey:SDFixateKey] && [SDUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"SDFixGrace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDEndtrial"];;
	}
	else {
		return nil;
    }
}

@end
