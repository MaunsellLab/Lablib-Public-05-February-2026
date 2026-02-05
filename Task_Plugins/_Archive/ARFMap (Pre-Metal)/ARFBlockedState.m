//
//  ARFBlockedState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFBlockedState.h"
#import "ARFUtilities.h"

@implementation ARFBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
//    schedule(&bNode, (PSCHED)&blockedTones, PRISYS - 1, 400, -1, NULL);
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
