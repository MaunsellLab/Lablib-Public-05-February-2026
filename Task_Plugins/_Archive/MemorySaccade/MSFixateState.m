//
//  MSFixateState.m
//  MemorySaccade
//
//  MSPreCueState.m
//    Created by John Maunsell on 2/25/06.
//    modified from MSPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006-2020 All rights reserved.
//

#import "MSFixateState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSFixateState

- (void)stateAction {
    
    keyCode = -1;
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey]) {                // fixation required && fixated
        [digitalOut outputEvent:kFixateDigitOutCode withData:(kFixateDigitOutCode + 1)];
        [task.dataDoc putEvent:@"fixate"];
        [scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil delayMS:trial.fixateMS * 0.8];
    }
    expireTime = [LLSystemUtil timeFromNow:trial.fixateMS];
}

- (NSString *)name {

    return @"MSFixate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && ![MSUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        incompleteCode = kBreak;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MSGoalon"];
    }
    return nil;
}

- (void)updateCalibration;
{
    long eyeIndex;
    
    for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
        if ([fixWindow inWindowDeg:(task.currentEyesDeg)[eyeIndex]]) {
            [task.eyeCalibrator updateCalibration:(task.currentEyesDeg)[eyeIndex] forEye:eyeIndex];
        }
    }
}


@end
