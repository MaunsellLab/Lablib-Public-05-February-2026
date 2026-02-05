//
// MSFixonState.m
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSFixonState.h"
//#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSFixonState

- (void)stateAction;
{
    [msTask.stimuli fixSpotOn];
    if ([msTask.defaults boolForKey:kMSPlaySoundsKey]) {
        [msTask playSoundNamed:@"fixOn"];
    }
}

- (NSString *)name;
{
    return @"MSFixon";
}

- (LLState *)nextState;
{
    if (msTask.mode == kTaskIdle) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    else if (msTask.behaveMonitor.state == kBehaveStateDone) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    else if (msTask.behaveMonitor.state == kBehaveStateReady) {
        return [msTask.stateSystem stateNamed:@"MSFixate"];
    }
    else {
        return nil;
    }
}

@end
