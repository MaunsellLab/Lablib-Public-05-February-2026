//
//  OPALeverDownState.m
//  OptiPulse2
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "OPALeverDownState.h"
#import "OPAUtilities.h"

@implementation OPALeverDownState

- (void)stateAction;
{
    leverDownTimeS = [LLSystemUtil getTimeS];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate" ifDefaultsKey:kOPADoSoundsKey];
}

- (NSString *)name;
{
    return @"OPALeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];;
    }
    if (!task.leverDown) {
        eotCode = kEOTWrong;
        return[task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPAStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
