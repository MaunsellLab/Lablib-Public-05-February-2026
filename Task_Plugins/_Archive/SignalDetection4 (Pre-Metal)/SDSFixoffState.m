//
//  SDSFixoffState.m
//  SignalDetection4
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSFixoffState.h"
//#import "SDSDigitalOut.h"
#import "SDSUtilities.h"

#define alpha        ((trial.validTrial) ? 10.0 : 20.0)
#define kBeta        2.0


@implementation SDSFixoffState

- (void)stateAction {
    float prob100, oriChangeDeg;
    LLFixTarget *targetSpot;

    [task.stimuli setFixSpot:NO];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kSDSTooFastMSKey]];
    //if ([[task defaults] boolForKey:kSDSDoSoundsKey]) {
    //    [[NSSound soundNamed:kFixOffSound] play];
    //}
    
    // Here we instruct the fake monkey to respond, using appropriate psychophysics.
    if ((rand() % 100) < kFAProb * 100.0) {                     // Force some fake monkey false alarms
        targetSpot = (!trial.nonTargetTrial) ? [task.stimuli nonTargetSpot] : [task.stimuli targetSpot];  // wrong target
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetSpot.azimuthDeg, targetSpot.elevationDeg)];
    }
    else {
        oriChangeDeg = fabs(trial.trialSide[trial.correctLoc].oriChangeDeg);
        if (oriChangeDeg == 0) {                                    // always correct on a non-target
            oriChangeDeg = 90.0;
        }
        prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(oriChangeDeg / alpha) * kBeta)));
        if ((rand() % 100) < prob100) {
            targetSpot = (trial.nonTargetTrial) ? [task.stimuli nonTargetSpot] : [task.stimuli targetSpot];
            [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetSpot.azimuthDeg, targetSpot.elevationDeg)];
        }
    }
}

- (NSString *)name {

    return @"SDSFixoff";
}

- (LLState *)nextState {
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey]) {
        if (![SDSUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"SDSEndtrial"];
        }
    }
    else if (keyCode != -1) {
        //eotCode = kEOTWrong;
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDSReact"];
    }
    else {
        return nil;
    }
}

@end
