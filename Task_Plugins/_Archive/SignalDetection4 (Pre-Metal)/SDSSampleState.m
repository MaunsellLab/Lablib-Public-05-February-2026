//
//  SDSSample.m
//  SignalDetection4
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSSampleState.h" 
#import "SDSUtilities.h"

@implementation SDSSampleState

- (void)stateAction;
{
    LLFixTarget *correctSpot;
    
    correctSpot = (trial.nonTargetTrial) ? [task.stimuli nonTargetSpot] : [task.stimuli targetSpot];
    [task.stimuli setGabors:YES stimType:kSampleStim cueForeColor:correctSpot.foreColor];

    //    if ([[task defaults] boolForKey:kSDSDoSoundsKey]) {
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
    if (!task.stimuli.gaborOn) {
        return [task.stateSystem stateNamed:@"SDSPostSample"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey]) {
        if (![SDSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    if (keyCode != -1) {
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    return nil;
}


@end
