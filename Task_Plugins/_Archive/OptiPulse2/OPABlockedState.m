//
//  OPABlockedState.m
//  OptiPulse2
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "OPABlockedState.h"
#import "OPAUtilities.h"

@implementation OPABlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAAcquireMSKey]];
}

- (NSString *)name {

    return @"OPABlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    if (!task.leverDown) {
        return [task.stateSystem stateNamed:@"OPAWaitLeverDown"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    return nil; 
}

@end
