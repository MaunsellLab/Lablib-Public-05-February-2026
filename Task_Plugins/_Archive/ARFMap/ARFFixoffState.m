//
// ARFFixoffState.m
// ARFMap
//
// Copyright 2018-2025 All rights reserved.
//
//

#import "ARFFixoffState.h"
#import "ARFUtilities.h"
#import "ARFDigitalOut.h"

@implementation ARFFixoffState

- (void)stateAction {
    
    long fixoffJitterMS;
    long fixoffDelayMS = 500;
    long fixoffDelayJitterPC = 25;
    
    // Delay between saccade and juice: 100 to 200 ms
    
    fixoffJitterMS = round((fixoffDelayMS * fixoffDelayJitterPC) / 100.0);
    fixoffDelayMS += arc4random() % (fixoffJitterMS + 1);
    
    [stimuli drawFixSpot];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    expireTime = [LLSystemUtil timeFromNow:fixoffDelayMS];
    NSLog(@"State: FixoffState");
}

- (NSString *)name {
    
    return @"ARFFixoff";
}

- (LLState *)nextState {
    
    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];
    }
    
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && ![ARFUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];
    }
    if (![stimuli stimulusOn]  && ([LLSystemUtil timeIsPast:expireTime])) {
        eotCode = kEOTCorrect;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];
    }
    
    return nil;
}

@end
