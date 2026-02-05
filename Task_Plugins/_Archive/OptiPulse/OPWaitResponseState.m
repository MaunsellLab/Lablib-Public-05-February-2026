//
//  OPWaitResponseState.m
//  OptiPulse
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "OPWaitResponseState.h"
#import "OPUtilities.h"

@implementation OPWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPRespLimitMSKey] -
                    [[NSUserDefaults standardUserDefaults] integerForKey:kOPTooFastMSKey]];
}

- (NSString *)name;
{
    return @"OPWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    if (![[NSUserDefaults standardUserDefaults] boolForKey:kOPDoFreeRunKey]) {
        if (!task.leverDown || task.keyCode != -1) {
            eotCode = kEOTCorrect;
            return [task.stateSystem stateNamed:@"OPEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            eotCode = kEOTFailed;
            return [task.stateSystem stateNamed:@"OPEndtrial"];;
        }
    }
    else if (!task.stimuli.stimulusOn) {
        eotCode = kEOTCorrect;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    return nil;
}

@end
