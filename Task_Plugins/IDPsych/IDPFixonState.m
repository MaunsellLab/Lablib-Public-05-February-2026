//
// IDPFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPFixonState.h"
#import "IDPUtilities.h"

@implementation IDPFixonState

- (void)stateAction {

    [task.stimuli fixSpotOn:0.75];
    [task.dataDoc putEvent:@"fixOn"];
    short trialCount = task.trialCounter;
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"IDPFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"IDPFixate"];
    }
    else {
        return nil;
    }
}
@end
