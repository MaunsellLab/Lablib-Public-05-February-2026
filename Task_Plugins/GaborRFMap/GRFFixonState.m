//
// GRFFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFFixonState.h"
#import "GRFUtilities.h"

@implementation GRFFixonState

- (void)stateAction;
{
    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:kFixOnDigitOutCode];
    [task playSoundNamed:@"fixon"];
}

- (NSString *)name;
{
    return @"GRFFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"GRFFixate"];
    }
    else {
        return nil;
    }
}
@end
