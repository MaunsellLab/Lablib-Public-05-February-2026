//
//  SDTFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTFixonState.h"
#import "SDTDigitalOut.h"
#import "SDTUtilities.h"

@implementation SDTFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDTAcquireMSKey]];
	if ([[task defaults] boolForKey:SDTDoSoundsKey]) {
        [[NSSound soundNamed:kFixOnSound] setVolume:0.3]; // settinf volume
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"SDTFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	if (![[task defaults] boolForKey:SDTFixateKey] && keyCode > -1) {
		return [[task stateSystem] stateNamed:@"SDTFixGrace"];
    }
	if ([[task defaults] boolForKey:SDTFixateKey] && [SDTUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"SDTFixGrace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"SDTEndtrial"];;
	}
	else {
		return nil;
    }
}

@end
