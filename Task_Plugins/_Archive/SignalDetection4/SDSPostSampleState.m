//
//  SDSPostSample
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSPostSampleState.h"
#import "SDSUtilities.h"

@implementation SDSPostSampleState

- (void)stateAction;
{
    long interstimMS, jitterPC;
    LLFixTarget *correctSpot;
    correctSpot = (trial.nonTargetTrial) ? [task.stimuli nonTargetSpot] : [task.stimuli targetSpot]; //Temporary: SG
    [task.dataDoc putEvent:@"postSample"];

    interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInterstimMSKey];
    jitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInterstimJitterPCKey];
    if (jitterPC > 0) {
        interstimMS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
    expireTime = [LLSystemUtil timeFromNow:interstimMS];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
        [(NSSound *)[NSSound soundNamed:kStimOnSound] stop];
    }
}

- (NSString *)name;
{
    return @"SDSPostSample";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSFixateKey]) {
        if (![SDSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    else if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDSTest"];
    }
    else {
        return nil;
    }
}

@end
