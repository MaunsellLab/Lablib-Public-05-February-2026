//
//  ARFStimulateState.m
//  ARFMap
//
//  Created by Poseidon on 1/4/18.
//

#import "ARFStimulateState.h"
#import "ARFUtilities.h"

@implementation ARFStimulateState

- (void)stateAction;
{
    keyCode = -1;
    
    [stimuli startStimSequence:YES];
    int delayMS = 400 + (arc4random()% (200+1));
    expireTime = [LLSystemUtil timeFromNow: delayMS];
}

- (NSString *)name {
    
    return @"ARFStimulate";
}

- (LLState *)nextState {
    
    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];;
    }
    
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoFixateKey] && ![ARFUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];;
    }
    if (![stimuli stimulusOn]  && ([LLSystemUtil timeIsPast:expireTime])) {
        eotCode = kEOTCorrect;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];;
    }

    return nil;
}


@end
