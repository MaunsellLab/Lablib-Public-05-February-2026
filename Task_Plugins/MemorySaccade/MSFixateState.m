//
// MSFixateState.m
// MemorySaccade
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSFixateState.h"
#import "MSUtilities.h"

@implementation MSFixateState

- (void)stateAction;
{
    if (![msTask.defaults boolForKey:kMSDoFreeRunKey]) {        // fixation required && fixated
        [msTask.digitalOut outputEventName:@"fixate" withData:kFixateDigitOutCode];
        [msTask.dataDoc putEvent:@"fixate"];
    }
    if ([msTask.defaults boolForKey:kMSPlaySoundsKey]) {
        [msTask playSoundNamed:@"fixate"];
    }
    expireTime = [LLSystemUtil timeFromNow:msTask.pT->fixateMS];
}


- (NSString *)name {

    return @"MSFixate";
}

- (LLState *)nextState;
{
    if (msTask.mode == kTaskIdle) {
        return [[msTask stateSystem] stateNamed:@"MSEndtrial"];
    }
    else if (msTask.behaveMonitor.state == kBehaveStateDone) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [msTask.stateSystem stateNamed:@"MSTargetStart"];
    }
    return nil;
}

@end
