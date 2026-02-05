//
//  SDRFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRFixonState.h"
#import "SDRDigitalOut.h"
#import "SDRUtilities.h"

@implementation SDRFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRAcquireMSKey]];
	if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
        [[NSSound soundNamed:kFixOnSound] setVolume:0.3]; // settinf volume
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"SDRFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	if (![[task defaults] boolForKey:SDRFixateKey] && keyCode > -1) {
		return [[task stateSystem] stateNamed:@"SDRFixGrace"];
    }
	if ([[task defaults] boolForKey:SDRFixateKey] && [SDRUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"SDRFixGrace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDREndtrial"];;
	}
	else {
		return nil;
    }
}

@end
