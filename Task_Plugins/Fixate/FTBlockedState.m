//
// FTBlockedState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTBlockedState.h"
#import "FTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation FTBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.acquireMS];
}

- (NSString *)name {

    return @"Blocked";
}

- (LLState *)nextState {

    if (task.behaveMonitor.doFreeRun || ![FTUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"Fixon"];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"Endtrial"];
    }
    return nil; 
}

@end
