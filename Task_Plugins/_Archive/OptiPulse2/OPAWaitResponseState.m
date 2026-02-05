//
//  OPAWaitResponseState.m
//  OptiPulse2
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "OPAWaitResponseState.h"
#import "OPAUtilities.h"

@implementation OPAWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPARespLimitMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:kOPATooFastMSKey]];
}

- (NSString *)name;
{
    return @"OPAWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];;
    }
    if (!task.leverDown || (task.keyCode != -1)) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTFailed;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];;
    }
    return nil;
}

@end
