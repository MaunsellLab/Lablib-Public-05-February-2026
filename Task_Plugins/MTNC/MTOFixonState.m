//
// MTOFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOFixonState.h"
#import "MTOUtilities.h"

@implementation MTOFixonState

- (void)stateAction {

    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    short trialCount = task.trialCounter;
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"MTOFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"MTOFixate"];
    }
    else {
        return nil;
    }
}
@end
