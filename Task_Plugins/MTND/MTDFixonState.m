//
// MTDFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDFixonState.h"
#import "MTDUtilities.h"

@implementation MTDFixonState

- (void)stateAction {

    short trialCount = task.trialCounter;
    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:trialCount];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"MTDFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"MTDFixate"];
    }
    else {
        return nil;
    }
}
@end
