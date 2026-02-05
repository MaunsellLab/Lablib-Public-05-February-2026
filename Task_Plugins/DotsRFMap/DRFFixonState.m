//
// DRFFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFFixonState.h"
#import "DRFUtilities.h"

@implementation DRFFixonState

- (void)stateAction;
{
    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:0x0];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"DRFFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"DRFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"DRFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"DRFFixate"];
    }
    else {
        return nil;
    }
}
@end
