//
//  MSDelyaState
//  MemorySaccade
//
//  Copyright 2015-2020 All rights reserved.
//

#import "MSDelayState.h"
#import "MSUtilities.h"

@implementation MSDelayState

- (void)stateAction;
{
    [task.stimuli setGoalSpotState:NO];
    expireTime = [LLSystemUtil timeFromNow:trial.delayMS];
}

- (NSString *)name;
{
    return @"MSDelay";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey]) {
        if (![MSUtilities inWindow:fixWindow]) {
            isSaccadeEarly = YES;
            return [task.stateSystem stateNamed:@"MSSaccade"];
        }
    }
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kBreak;
        return [task.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MSFixoff"];;
    }
    else {
        return nil;
    }
}

@end
