//
// RFIntertrialState.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFIntertrialState.h"
#import "RFMapUtilityFunctions.h"

@implementation RFIntertrialState

- (void)stateAction {

    stimuli.behaviorMode = kBehaviorRunning;
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kRFIntertrialMSKey]];   
    stimulusType = [[NSUserDefaults standardUserDefaults] integerForKey:kRFStimTypeKey];

    // update the fixtation and response windows
    [fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kRFFixWindowWidthDegKey] / 2.0];
}

- (NSString *)name {

    return @"RFIntertrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"RFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"RFStartTrial"];
    }
    return nil;
}

@end
