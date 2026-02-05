//
//  ARFFixonState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFFixonState.h"
#import "ARFUtilities.h"
#import "ARFDigitalOut.h"

@implementation ARFFixonState

- (void)stateAction;
{
    [stimuli setFixSpotState:YES];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
    
	[[task dataDoc] putEvent:@"fixOn"];
    [digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:ARFAcquireMSKey]];
	if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
		[[NSSound soundNamed:kFixOnSound] play];
	}
}

- (NSString *)name;
{
    return @"ARFFixon";
}

- (LLState *)nextState;
{
	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"ARFEndtrial"];
	}
    
    if (![[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && keyCode > -1) {
        return [[task stateSystem] stateNamed:@"ARFFixate"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && [ARFUtilities inWindow:fixWindow])  {
        return [[task stateSystem] stateNamed:@"ARFFixate"];
    }
    
	//if (![[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey]) {
	//	return [[task stateSystem] stateNamed:@"ARFMap"];
    //}
	//else if ([ARFUtilities inWindow:fixWindow])  {
	//	return [[task stateSystem] stateNamed:@"ARFMap"];
    //}
    
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"ARFEndtrial"];
	}
	else {
		return nil;
    }
}

@end
