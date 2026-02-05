//
//  MSBlockedState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSBlockedState.h"
#import "MSUtilities.h"

@implementation MSBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
//    schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:MSAcquireMSKey]];
}

- (NSString *)name {

    return @"MSBlocked";
}

- (LLState *)nextState {

    if (![[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] || ![MSUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"MSFixon"];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    return nil; 
}

@end

