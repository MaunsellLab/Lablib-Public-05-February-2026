//
//  MTNFixonState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTNFixonState.h"
#import "MTNUtilities.h"

@implementation MTNFixonState

- (void)stateAction {

    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    short trialCount = task.trialCounter;
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"MTNFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"MTNFixate"];
    }
    else {
        return nil;
    }
}
@end
