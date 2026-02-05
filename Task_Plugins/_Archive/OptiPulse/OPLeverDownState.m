//
//  OPLeverDownState.m
//  OptiPulse
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "OPLeverDownState.h"
#import "OPUtilities.h"

@implementation OPLeverDownState

- (void)stateAction;
{
    leverDownTimeS = [LLSystemUtil getTimeS];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate" ifDefaultsKey:kOPDoSoundsKey];
}

- (NSString *)name;
{
    return @"OPLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    if (!task.leverDown && ![[NSUserDefaults standardUserDefaults] boolForKey:kOPDoFreeRunKey]) {
        eotCode = kEOTWrong;
        return[task.stateSystem stateNamed:@"OPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
