//
//  SDSSaccadeState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSSaccadeState.h"
#import "SDSUtilities.h"

@implementation SDSSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [stimTrainDevice outputDigitalEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode+1)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSSaccadeTimeMSKey]];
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
