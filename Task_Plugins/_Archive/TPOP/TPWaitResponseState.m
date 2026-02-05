//
//  TPWaitResponseState.m
//  TPOP
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "TPWaitResponseState.h"
#import "TPUtilities.h"

@implementation TPWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kTPRespLimitMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:kTPTooFastMSKey]];
}

- (NSString *)name;
{
    return @"TPWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    if (!task.leverDown || (keyCode != -1)) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"TPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    return nil;
}

@end
