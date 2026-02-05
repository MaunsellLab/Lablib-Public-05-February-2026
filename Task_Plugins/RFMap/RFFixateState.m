//
// Fixate.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFFixateState.h"
#import "RFUtilities.h"

@implementation RFFixateState

- (void)stateAction {

    stimuli.behaviorMode = kBehaviorFixating;
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kRFDoFixateKey]) {                // fixation required && fixated
        [task.dataDoc putEvent:@"fixate"];
        [task playSoundNamed:@"fixate"];
    }
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kRFPreStimMinMSKey]];
}

- (NSString *)name;
{
    return @"Fixate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"RFEndTrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"RFEndTrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"RFEndTrial"];
    }
    return nil;
}

@end
