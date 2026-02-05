//
//  MSTooFastState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSTooFastState.h"
#import "MSUtilities.h"

@implementation MSTooFastState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"tooFast"];
    expireTime = [LLSystemUtil timeFromNow:trial.tooFastMS];
}

- (NSString *)name {

    return @"MSTooFast";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey]) {
        if (![MSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            isSaccadeTooFast = YES;
            return [task.stateSystem stateNamed:@"MSSaccade"];
        }
    }
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        incompleteCode = kTooFast;
        return [task.stateSystem stateNamed:@"MSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MSReact"];
    }
    return nil;
}

@end
