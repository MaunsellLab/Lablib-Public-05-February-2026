//
// SDTFixateState.m
// SignalDetection5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTFixateState.h"
#import "SDTUtilities.h"

@implementation SDTFixateState

- (void)stateAction;
{
    long fixateMS = [task.defaults integerForKey:kSDTFixateMSKey];
    long fixJitterPC = [task.defaults integerForKey:kSDTFixJitterPCKey];
        
    [NSSound soundNamed:@"fixate"].volume = 0.3;
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDTPlaySoundsKey]) {
        [task playSoundNamed:@"fixate"];
    }
    if (fixJitterPC > 0){
        long fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += rand() % (fixJitterMS + 1);
    }
    if (![task.defaults boolForKey:kSDTDoFreeRunKey]) {   // fixation required && fixated
        [task.digitalOut outputEventName:@"fixate" withData:fixateMS];
        [task.dataDoc putEvent:@"fixate"];
    }
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name;
{
    return @"SDTFixate";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"SDTEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDTStartStim"];
    }
    return nil;
}

@end
