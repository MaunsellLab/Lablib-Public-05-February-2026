//
//  PDFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDFixonState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

@implementation PDFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDAcquireMSKey]];
	if ([[task defaults] boolForKey:PDDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"PDFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	if (![[task defaults] boolForKey:PDFixateKey] && keyCode > -1) {
		return [[task stateSystem] stateNamed:@"PDFixGrace"];
    }
	if ([[task defaults] boolForKey:PDFixateKey] && [PDUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"PDFixGrace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
	else {
		return nil;
    }
}

@end
