//
//  MSGoalonState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSGoalonState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSGoalonState

- (void)stateAction {
    
    expireTime = [LLSystemUtil timeFromNow:trial.goalDurMS];
    [task.stimuli setGoalSpotState:YES];
}

- (NSString *)name {

    return @"MSGoalon";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && ![MSUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        isSaccadeEarly = YES;
        return [task.stateSystem stateNamed:@"MSSaccade"];
    }
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kBreak;
        return [task.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"MSDelay"];;
    }
    else {
        return nil;
    }
}

@end
