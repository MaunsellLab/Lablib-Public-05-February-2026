//
//  SDSSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSSaccadeState.h"
//#import "SDSDigitalOut.h"
#import "SDSUtilities.h"

@implementation SDSSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
//    [digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
    [stimTrainDevice outputDigitalEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"SDSSaccade";
}

- (LLState *)nextState;
{    
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([SDSUtilities inWindow:targetWindow]) {
        eotCode = (trial.nonTargetTrial) ? kEOTWrong : kEOTCorrect;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([SDSUtilities inWindow:nonTargetWindow]) {
        eotCode = (trial.nonTargetTrial) ? kEOTCorrect : kEOTFailed;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        eotCode = kEOTIgnored;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    return nil;
}

@end
