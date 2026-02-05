//
// IDMSaccadeState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMSaccadeState.h"
#import "IDMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDMSaccadeState

- (void)stateAction;
{
    [IDMTask.dataDoc putEvent:@"saccade"];
    [IDMTask.digitalOut outputEventName:@"saccade" withData:0.0];
    
    // If the targets aren't on, the animal has left the fix window early.  We don't want the targets to be
    // on when fixation arrives in a target window, so disable all stimuli before waiting for the saccade to
    // complete.  endTrial will call stopAllStimuli again, but that will be harmless
    if (!IDMTask.stimuli.targetsOn) {
        [IDMTask.stimuli stopAllStimuli];
    }
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDMSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"IDMSaccade";
}

- (LLState *)nextState;
{
    if (IDMTask.mode == kTaskIdle) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    return nil;
}

@end
