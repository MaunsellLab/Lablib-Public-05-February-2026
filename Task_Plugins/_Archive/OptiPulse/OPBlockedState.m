//
//  OPBlockedState.m
//  OptiPulse
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "OPBlockedState.h"
#import "OPUtilities.h"

@implementation OPBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAcquireMSKey]];
}

- (NSString *)name {

    return @"OPBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];
    }
    if (!task.leverDown) {
        return [task.stateSystem stateNamed:@"OPWaitLeverDown"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"OPEndtrial"];
    }
    return nil; 
}

@end
