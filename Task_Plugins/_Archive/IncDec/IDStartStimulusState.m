//
//  IDStartStimulusState.m
//  IncDec
//  Copyright 2016-2021 All rights reserved.
//

#import "IDStartStimulusState.h"

@implementation IDStartStimulusState

- (void)stateAction;
{
    [task.stimuli presentStimulus:&trial];
}

- (NSString *)name;
{
    return @"IDStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown && ![[NSUserDefaults standardUserDefaults] boolForKey:kIDDoFreeRunKey]) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (task.stimuli.stimulusOn) {                          // wait for stimulus to appear on the display
        return [task.stateSystem stateNamed:@"IDTooFast"];
    }
    return nil;
}

@end
