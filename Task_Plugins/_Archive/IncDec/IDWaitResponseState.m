//
//  IDWaitResponseState.m
//  IncDec
//  Copyright (c) 2016-2021. All rights reserved.
//

#import "IDWaitResponseState.h"
#import "IDUtilities.h"

@implementation IDWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDRespLimitMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:kIDTooFastMSKey]];
}

- (NSString *)name;
{
    return @"IDWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown || [[NSUserDefaults standardUserDefaults] boolForKey:kIDDoFreeRunKey]) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    return nil;
}

@end
