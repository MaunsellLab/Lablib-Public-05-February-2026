//
//  TPLeverDownState.m
//  TPOP
//
//  Copyright (c) 2016-2020 All rights reserved.
//

#import "TPLeverDownState.h"
#import "TPUtilities.h"

@implementation TPLeverDownState

- (void)stateAction {

    [task.dataDoc putEvent:@"leverDown"];
    leverDownTimeS = [LLSystemUtil getTimeS];
    expireTime = [LLSystemUtil timeFromNow:trial.preStimMS];
    [task playSoundNamed:@"fixate" ifDefaultsKey:kTPDoSoundsKey];
}

- (NSString *)name;
{
    return @"TPLeverDown";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    if (!task.leverDown) {
        eotCode = kEOTWrong;
        return[task.stateSystem stateNamed:@"TPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"TPStartStimulus"];;
    }
    else {
        return nil;
    }
}

@end
