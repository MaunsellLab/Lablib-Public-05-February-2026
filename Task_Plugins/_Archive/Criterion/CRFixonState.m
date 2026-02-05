//
//  CRFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRFixonState.h"
#import "CRDigitalOut.h"
#import "CRUtilities.h"

@implementation CRFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:0x0010 withData:0x0011];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRAcquireMSKey]];
	if ([[task defaults] boolForKey:CRDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"CRFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:CRFixateKey] && keyCode > -1) {
		return [[task stateSystem] stateNamed:@"CRFixGrace"];
    }
	if ([[task defaults] boolForKey:CRFixateKey] && [CRUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"CRFixGrace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kMyEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	else {
		return nil;
    }
}

@end
