//
// ARFFixonState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFFixonState.h"
#import "ARFUtilities.h"
#import "ARFDigitalOut.h"

@implementation ARFFixonState

- (void)stateAction;
{
    
    [stimuli drawFixSpot];
    [[task synthDataDevice] setEyeTargetOn:NSMakePoint(0, 0)];
    
	[[task dataDoc] putEvent:@"fixOn"];
    //[digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
    [stimTrainDevice outputDigitalEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
	expireTime = [LLSystemUtil timeFromNow:
			[[NSUserDefaults standardUserDefaults] integerForKey:ARFAcquireMSKey]];
	if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
		[[NSSound soundNamed:@"fixOn"] play];
	}
    
        NSLog(@"State: ARFFixon");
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
