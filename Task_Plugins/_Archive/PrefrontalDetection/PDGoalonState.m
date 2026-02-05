//
//  PDGoalonState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDGoalonState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

@implementation PDGoalonState

- (void)stateAction {
    
    long goalJitterMS;
    long goalMS = [[task defaults] integerForKey:PDGoalOnMSKey];
    long goalJitterPC = [[task defaults] integerForKey:PDGoalJitterPCKey];

    [stimuli setGoalSpot:YES];
	[[task dataDoc] putEvent:@"goalOn"];
	[digitalOut outputEvent:kGoalOnDigitOutCode withData:(kGoalOnDigitOutCode + 1)];
    
    if (goalJitterPC > 0){
        goalJitterMS = round((goalMS * goalJitterPC) / 100.0);
        goalMS += rand() % (goalJitterMS + 1);
    }
    
	expireTime = [LLSystemUtil timeFromNow:goalMS];
	
}

- (NSString *)name {

    return @"PDGoalon";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		eotCode = kEOTQuit;
		return [[task stateSystem] stateNamed:@"PDEndtrial"];;
	}
    if ([[task defaults] boolForKey:PDFixateKey] && ![PDUtilities inWindow:fixWindow]) {
//        eotCode = kEOTBroke;
//        return [[task stateSystem] stateNamed:@"PDEndtrial"];
        isSaccadeEarly = YES;
        NSLog(@"isSaccadeEarly = YES");
        return [[task stateSystem] stateNamed:@"PDSaccade"];
    }
	if ([LLSystemUtil timeIsPast:expireTime]) {
		eotCode = kEOTIgnored;
		return [[task stateSystem] stateNamed:@"PDSample"];;
	}
	else {
		return nil;
    }
}

@end
