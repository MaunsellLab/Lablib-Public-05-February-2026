//
//  CPFixonState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPFixonState.h"
#import "CPUtilities.h"

@implementation CPFixonState

- (void)stateAction {

    [stimuli setFixSpot:YES];
    [[task synthDataDevice] doLeverDown];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPAcquireMSKey]];
	if ([[task defaults] boolForKey:CPDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name {

    return @"Fixon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        eotCode = extendedEotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	if (![[task defaults] boolForKey:CPFixateKey]) { 
		return [[task stateSystem] stateNamed:@"Precue"];
    }
	else if ([CPUtilities inWindow:fixWindow])  {
		return [[task stateSystem] stateNamed:@"Fix Grace"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = extendedEotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"Endtrial"];
	}
	else {
		return nil;
    }
}

@end
