//
//  STCResponseState.m
//  Staircase
//  Copyright (c) 2018-2020 All rights reserved.
//

#import "STCResponseState.h"
#import "STCUtilities.h"

@implementation STCResponseState

- (void)stateAction;
{
    [task.RT setResponseTime:-1];                           // set response time if there is no lever-based response
//    task.RT.responseTimeMS = ([LLSystemUtil getTimeS] - task.RT.leverDownTimeS) * 1000.0;
    
    // If the stimulus hasn't been presented, this is a false alarm during the pre-stimulus period.  This will
    // get a negative reaction time assigned.
    
    if (task.RT.stimulusOnTimeS < 0) {
        task.RT.reactTimeMS = task.RT.responseTimeMS - STCTrial.preStimMS;
        eotCode = kEOTWrong;
    }
    
    // If the stimulus has been presented, compute the reaction time and decide whether it was too fast.  If we
    // have a photodiode time, use that directly because it will be more accurate.
    
    else {
        task.RT.reactTimeMS = (task.RT.diodeTimeMS > 0) ? task.RT.responseTimeMS - task.RT.diodeTimeMS :
        task.RT.responseTimeMS - (task.RT.stimulusOnTimeS - task.RT.leverDownTimeS) * 1000.0;
        eotCode = (task.RT.reactTimeMS > [[NSUserDefaults standardUserDefaults] integerForKey:kSTCTooFastMSKey]) ?
        kEOTCorrect : kEOTWrong;
   }
}

- (NSString *)name;
{
    return @"STCResponse";
}

- (LLState *)nextState;
{
    return [task.stateSystem stateNamed:@"STCEndtrial"];
}

@end
