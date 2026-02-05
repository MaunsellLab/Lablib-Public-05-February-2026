//
// IDKSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKSaccadeState.h"
#import "IDKUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDKSaccadeState

- (void)stateAction;
{
    [IDKTask.dataDoc putEvent:@"saccade"];
    [IDKTask.digitalOut outputEventName:@"saccade" withData:0.0];
    
    // If the targets aren't on, the animal has left the fix window early.  We don't want the targets to be
    // on when fixation arrives in a target window, so disable all stimuli before waiting for the saccade to
    // complete.  endTrial will call stopAllStimuli again, but that will be harmless
    if (!IDKTask.stimuli.targetsOn) {
        [IDKTask.stimuli stopAllStimuli];
    }
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDKSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"IDKSaccade";
}

- (LLState *)nextState;
{
    if (IDKTask.mode == kTaskIdle) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDKTask.stateSystem stateNamed:@"IDKEndtrial"];
    }
    return nil;
}

@end
