//
// ARFStimulateState.m
// ARFMap
//
// Copyright 2018-2025 All rights reserved.
//

#import "ARFStimulateState.h"
#import "ARFUtilities.h"

@implementation ARFStimulateState

- (void)stateAction;
{
    keyCode = -1;
    NSLog(@"State: ARFStimulate");
    [stimuli startStimSequence:YES]; // auditory stim
    
    
    int delayMS = 400 + (arc4random()% (200+1));
    expireTime = [LLSystemUtil timeFromNow: delayMS];
    NSLog(@"Stimulus On = %hhd",[stimuli stimulusOn]);
}

- (NSString *)name {
    
    return @"ARFStimulate";
    //return @"ARFMap";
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
        return [[task stateSystem] stateNamed:@"ARFFixoff"];
    }

    return nil;
}

@end
