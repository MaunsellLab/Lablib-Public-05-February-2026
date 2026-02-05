//
//  IDBlockedState.m
//  IncDec
//
//  Copyright (c) 2016-2021 All rights reserved.
//

#import "IDBlockedState.h"
#import "IDUtilities.h"

@implementation IDBlockedState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"blocked"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDAcquireMSKey]];
}

- (NSString *)name {

    return @"IDBlocked";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown) {
        return [task.stateSystem stateNamed:@"IDWaitLeverDown"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    return nil; 
}

@end
