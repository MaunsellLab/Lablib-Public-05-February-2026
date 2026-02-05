//
// IDKFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKFixonState.h"
#import "IDKUtilities.h"

@implementation IDKFixonState

- (void)stateAction {

    [IDKTask.stimuli fixSpotOn:0.75];
    [IDKTask.dataDoc putEvent:@"fixOn"];
    short trialCount = IDKTask.trialCounter;
    [IDKTask.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [IDKTask playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"IDKFixon";
}

- (LLState *)nextState {

    if (IDKTask.mode == kTaskIdle) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    else if (IDKTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    else if (IDKTask.behaveMonitor.state == kBehaveStateReady) {
        return [IDKTask.stateSystem stateNamed:@"IDKFixate"];
    }
    else {
        return nil;
    }
}
@end
