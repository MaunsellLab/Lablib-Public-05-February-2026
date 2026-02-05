//
// IDRSaccadeState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRSaccadeState.h"
#import "IDRUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDRSaccadeState

- (void)stateAction;
{
    [IDRTask.dataDoc putEvent:@"saccade"];
    [IDRTask.digitalOut outputEventName:@"saccade" withData:0.0];
    
    // If the targets aren't on, the animal has left the fix window early.  We don't want the targets to be
    // on when fixation arrives in a target window, so disable all stimuli before waiting for the saccade to
    // complete.  endTrial will call stopAllStimuli again, but that will be harmless
    if (!IDRTask.stimuli.targetsOn) {
        [IDRTask.stimuli stopAllStimuli];
    }
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDRSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"IDRSaccade";
}

- (LLState *)nextState;
{
    if (IDRTask.mode == kTaskIdle) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDRTask.stateSystem stateNamed:@"IDREndtrial"];
    }
    return nil;
}

@end
