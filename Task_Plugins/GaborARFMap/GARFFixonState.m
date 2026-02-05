//
// GARFFixonState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFFixonState.h"
#import "GARFUtilities.h"

@implementation GARFFixonState

- (void)stateAction;
{
    [task.stimuli fixSpotOn];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:kFixOnDigitOutCode];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kGARFPlaySoundsKey]) {
        [task playSoundNamed:@"fixon"];
    }
}

- (NSString *)name;
{
    return @"GARFFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"GARFEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"GARFFixate"];
    }
    else {
        return nil;
    }
}
@end
