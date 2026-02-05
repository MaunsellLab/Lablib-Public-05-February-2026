//
//  SDSSample.m
//  SignalDetection4
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSSampleState.h" 
#import "SDSUtilities.h"

@implementation SDSSampleState

- (void)stateAction;
{
    LLFixTarget *correctSpot;
    
    correctSpot = (trial.nonTargetTrial) ? [task.stimuli nonTargetSpot] : [task.stimuli targetSpot];
//    [task.stimuli setCueSpot:YES location:trial.correctLoc foreClr:correctSpot.foreColor];        //Temporary: SG
    [task.stimuli presentStimulus:(currentStimType = kSampleStim)];

    //    if ([[task defaults] boolForKey:SDSDoSoundsKey]) {
    //        [[NSSound soundNamed:kStimOnSound] play];
    //    }
}

- (NSString *)name {

    return @"SDSSample";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if (![task.stimuli stimulusOn]) {
        return [task.stateSystem stateNamed:@"SDSPostSample"];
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
    return nil;
}

@end
