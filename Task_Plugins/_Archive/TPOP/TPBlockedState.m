//
//  TPBlockedState.m
//  TPOP
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "TPBlockedState.h"
#import "TPUtilities.h"

@implementation TPBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:(long)[[NSUserDefaults standardUserDefaults] integerForKey:kTPAcquireMSKey]];
}

- (NSString *)name {

    return @"TPBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    if (!task.leverDown) {
        return [task.stateSystem stateNamed:@"TPWaitLeverDown"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    return nil; 
}

@end
