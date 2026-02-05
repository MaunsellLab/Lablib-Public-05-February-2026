//
//  MRFixonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRFixonState.h"
#import "MRDigitalOut.h"

@implementation MRFixonState

- (void)stateAction;
{
    [stimuli setFixSpot:YES];
	[[task dataDoc] putEvent:@"fixOn"];
	[stimTrainDevice outputEvent:0x0010 withData:0x0011];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MRAcquireMSKey]];
	if ([[task defaults] boolForKey:MRDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"MRFixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kMyEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];;
	}
	if (![[task defaults] boolForKey:MRFixateKey]) { 
		return [[task stateSystem] stateNamed:@"MRFixate"];
    }
	else if ([fixWindow inWindowDeg:[task currentEyeDeg]])  {
		return [[task stateSystem] stateNamed:@"MRFixGrace"];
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
