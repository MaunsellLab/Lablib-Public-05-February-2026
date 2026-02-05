//
//  MTCFixonState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCFixonState.h"
#import "MTCUtilities.h"

@implementation MTCFixonState

- (void)stateAction {

    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    short trialCount = task.trialCounter;
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"MTCFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"MTCFixate"];
    }
    else {
        return nil;
    }
}
@end
