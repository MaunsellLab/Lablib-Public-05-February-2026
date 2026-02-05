//
// SDTFixonState.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTFixonState.h"
#import "SDTUtilities.h"

@implementation SDTFixonState

- (void)stateAction;
{
    [task.stimuli fixSpotOn];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDTAcquireMSKey]];
}

- (NSString *)name;
{
    return @"SDTFixon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"SDTFixate"];
    }
    else {
        return nil;
    }
}

@end
