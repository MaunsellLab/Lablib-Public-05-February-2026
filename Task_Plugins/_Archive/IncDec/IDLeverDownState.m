//
//  IDLeverDownState.m
//  IncDec
//
//  Copyright (c) 2017-2021 All rights reserved.
//

#import "IDLeverDownState.h"
#import "IDUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDLeverDownState

- (void)stateAction;
{
    leverDownTimeS = [LLSystemUtil getTimeS];
//    [task.stimController atomicEnable:nil photodiodeFrame:0];       // photodiode (if we're using it
    [task.nidaq start:nidaqTask];                                   // programmatic start if photodiode not used
    expireTime = [LLSystemUtil timeFromNow:                         // ramp takes half the preStim minimum
        [[NSUserDefaults standardUserDefaults] integerForKey:kIDMinPreStimMSKey] / 2];
    [task playSoundNamed:@"fixate" ifDefaultsKey:kIDDoSoundsKey];
}

- (NSString *)name;
{
    return @"IDLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown && ![[NSUserDefaults standardUserDefaults] boolForKey:kIDDoFreeRunKey]) {
        eotCode = kEOTWrong;
        return[task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"IDRampDone"];
    }
    else {
        return nil;
    }
}

@end
