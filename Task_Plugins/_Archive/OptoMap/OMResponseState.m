//
//  OMResponseState.m
//  OptoMap
//  Copyright (c) 2018-2020 All rights reserved.
//

#import "OMResponseState.h"
#import "OMUtilities.h"

@implementation OMResponseState

- (void)stateAction;
{
    task.responseTimeMS = ([LLSystemUtil getTimeS] - task.leverDownTimeS) * 1000.0;
    
    // If the stimulus hasn't been presented, this is a false alarm during the pre-stimulus period.  This will
    // get a negative reaction time assigned.
    
    if (task.stimulusOnTimeS < 0) {
        task.reactTimeMS = task.responseTimeMS - trial.preStimMS;
        eotCode = kEOTWrong;
    }
    
    // If the stimulus has been presented, compute the reaction time and decide whether it was too fast.  If we
    // have a photodiode time, use that directly because it will be more accurate.
    
    else {
        task.reactTimeMS = (task.diodeTimeMS > 0) ? task.responseTimeMS - task.diodeTimeMS :
                task.responseTimeMS - (task.stimulusOnTimeS - task.leverDownTimeS) * 1000.0;
        eotCode = (task.reactTimeMS > [[NSUserDefaults standardUserDefaults] integerForKey:kOMTooFastMSKey]) ?
        kEOTCorrect : kEOTWrong;
   }
}

- (NSString *)name;
{
    return @"OMResponse";
}

- (LLState *)nextState;
{
    return [task.stateSystem stateNamed:@"OMEndtrial"];;
}

@end
