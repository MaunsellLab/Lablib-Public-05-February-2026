//
//  OCFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCFixonState.h"
#import "OCDigitalOut.h"
#import "OCUtilities.h"

@implementation OCFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[digitalOut outputEvent:0x0010 withData:0x0011];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCAcquireMSKey]];
	if ([[task defaults] boolForKey:OCDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"OCFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:OCFixateKey]) { 
		return [[task stateSystem] stateNamed:@"OCFixate"];
    }
	else if ([OCUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"OCFixGrace"];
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
