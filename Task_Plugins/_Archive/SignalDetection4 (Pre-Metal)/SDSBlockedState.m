//
//  SDSBlockedState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSBlockedState.h"
#import "SDSUtilities.h"

@implementation SDSBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
//    schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSAcquireMSKey]];
}

- (NSString *)name {

    return @"SDSBlocked";
}

- (LLState *)nextState {

    if (![[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey] || ![SDSUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"SDSFixon"];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    return nil; 
}

@end
