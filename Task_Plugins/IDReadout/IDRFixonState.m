//
// IDRFixonState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRFixonState.h"
#import "IDRUtilities.h"

@implementation IDRFixonState

- (void)stateAction {

    [IDRTask.stimuli fixSpotOn:0.75];
    [IDRTask.dataDoc putEvent:@"fixOn"];
    short trialCount = IDRTask.trialCounter;
    [IDRTask.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [IDRTask playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"IDRFixon";
}

- (LLState *)nextState {

    if (IDRTask.mode == kTaskIdle) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    else if (IDRTask.behaveMonitor.state == kBehaveStateDone) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    else if (IDRTask.behaveMonitor.state == kBehaveStateReady) {
        return [IDRTask.stateSystem stateNamed:@"IDRFixate"];
    }
    else {
        return nil;
    }
}
@end
