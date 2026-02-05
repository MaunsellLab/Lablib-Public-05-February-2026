//
//  IDRampDoneState.m
//  IncDec
//
//  Copyright (c) 2017-2021 All rights reserved.
//

#import "IDRampDoneState.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDRampDoneState

- (void)stateAction;
{
    long doneCounter = 0;

    expireTime = [LLSystemUtil timeFromNow:                         // ramp takes half the preStim minimum
            trial.preStimMS - [[NSUserDefaults standardUserDefaults] integerForKey:kIDMinPreStimMSKey] / 2];
    while (![nidaqTask isDone]) {
        if (++doneCounter > 100) {
            NSLog(@"IDRampDoneState -stateAction: Oh no! The isDone loop isn't terminating!");
            break;
        }
        sleep(0.010);
    }
    nidaqTask = [task.nidaq pairedPulsesWithChannel0:task.stimuli.pulseProfile channel1:nil];
}

- (NSString *)name;
{
    return @"IDRampDone";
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
        return [task.stateSystem stateNamed:@"IDStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
