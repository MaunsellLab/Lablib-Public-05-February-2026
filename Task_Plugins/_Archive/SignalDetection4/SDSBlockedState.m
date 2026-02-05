//
//  SDSBlockedState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSBlockedState.h"
#import "SDSUtilities.h"

@implementation SDSBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSAcquireMSKey]];
}

- (NSString *)name {

    return @"SDSBlocked";
}

- (LLState *)nextState {

    if (![[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey] || ![SDSUtilities inWindow:fixWindow]) {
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
