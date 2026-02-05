//
// IDMFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMFixonState.h"
#import "IDMUtilities.h"

@implementation IDMFixonState

- (void)stateAction {

    [IDMTask.stimuli fixSpotOn:0.75];
    [IDMTask.dataDoc putEvent:@"fixOn"];
    short trialCount = IDMTask.trialCounter;
    [IDMTask.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [IDMTask playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"IDMFixon";
}

- (LLState *)nextState {

    if (IDMTask.mode == kTaskIdle) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    else if (IDMTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    else if (IDMTask.behaveMonitor.state == kBehaveStateReady) {
        return [IDMTask.stateSystem stateNamed:@"IDMFixate"];
    }
    else {
        return nil;
    }
}
@end
