//
// ARFBlockedState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFBlockedState.h"
#import "ARFUtilities.h"

@implementation ARFBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:
            [[NSUserDefaults standardUserDefaults] integerForKey:ARFAcquireMSKey]];
}

- (NSString *)name {

    return @"ARFBlocked";
}

- (LLState *)nextState {

    if (![[NSUserDefaults standardUserDefaults] boolForKey:ARFDoARFMapKey] || 
                        ![ARFUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"ARFFixon"];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"ARFEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"ARFEndtrial"];
    }
    return nil; 
}

@end
