//
//  RFBlockedState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2004-2022 All rights reserved.
//

#import "RFBlockedState.h"

@implementation RFBlockedState

- (void)stateAction {

    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kRFAcquireMSKey]];
}

- (NSString *)name {

    return @"Blocked";
}

- (LLState *)nextState {

    if (![[NSUserDefaults standardUserDefaults] boolForKey:kRFDoFixateKey] || ![fixWindow inWindowDeg:task.currentEyeDeg]) {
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
