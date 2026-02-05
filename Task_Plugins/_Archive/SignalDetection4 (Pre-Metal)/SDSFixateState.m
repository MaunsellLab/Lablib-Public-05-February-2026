//
//  SDSFixateState.m
//  SignalDetection4
//
//    Created by John Maunsell on 2/25/06.
//    modified from SDSPreCueState.m by Incheol Kang on 12/8/06
//
//  Copyright 2006-2020 All rights reserved.
//

#import "SDSFixateState.h"
#import "SDSUtilities.h"

@implementation SDSFixateState

- (void)stateAction {
    long fixJitterMS;
    long fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixateMSKey];
    long fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixJitterPCKey];
        
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSDoSoundsKey]) {
        [NSSound soundNamed:kFixateSound].volume = 0.3;
        [[NSSound soundNamed:kFixateSound] play];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey]) {                // fixation required && fixated
        [stimTrainDevice outputDigitalEvent:kFixateDigitOutCode withData:(kFixateDigitOutCode+1)];
        [task.dataDoc putEvent:@"fixate"];
        [scheduler schedule:@selector(updateCalibration) toTarget:self withObject:nil delayMS:fixateMS * 0.8];
    }
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += rand() % (fixJitterMS + 1);
    }    
    expireTime = [LLSystemUtil timeFromNow:fixateMS];
}

- (NSString *)name {

    return @"SDSFixate";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey] && ![SDSUtilities inWindow:fixWindow]) {
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDSSample"];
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
