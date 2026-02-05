//
//  MSSaccadeState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSSaccadeState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSSaccadeState

- (void)stateAction {

    [task.dataDoc putEvent:@"saccade"];
    [digitalOut outputEvent:kSaccadeDigitOutCode withData:(kSaccadeDigitOutCode + 1)];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:MSSaccadeTimeMSKey]];
}

- (NSString *)name;
{
    return @"MSSaccade";
}

- (LLState *)nextState;
{    
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];
    }
    if (isSaccadeEarly) {
        eotCode = kEOTBroke;
        if ([MSUtilities inWindow:respWindow]) {
            incompleteCode = kEarly;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            incompleteCode = kBreak;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
    }
    if (isSaccadeTooFast) {
        eotCode = kEOTBroke;
        if ([MSUtilities inWindow:respWindow]) {
            incompleteCode = kTooFast;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {
            incompleteCode = kBreak;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
    }
    if (!isSaccadeEarly && !isSaccadeTooFast) {
        if ([MSUtilities inWindow:respWindow]) {
            eotCode = kEOTCorrect;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
        if ([LLSystemUtil timeIsPast:expireTime]) {             // misdirected
            eotCode = kEOTWrong;
            return [task.stateSystem stateNamed:@"MSEndtrial"];
        }
    }
    return nil;
}

@end
