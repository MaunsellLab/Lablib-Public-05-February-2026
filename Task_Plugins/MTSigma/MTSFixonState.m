//
// MTSFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSFixonState.h"
#import "MTSUtilities.h"

@implementation MTSFixonState

- (void)stateAction {

    short trialCount = task.trialCounter;
    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"MTSFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTSEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"MTSFixate"];
    }
    else {
        return nil;
    }
}
@end
