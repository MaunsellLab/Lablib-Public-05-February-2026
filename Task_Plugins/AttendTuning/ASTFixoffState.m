//
//  ASTFixoffState.m
//  AttendTuning
//
//  Copyright 2006-2023. All rights reserved.
//

#import "ASTFixoffState.h"
//#import "ASTDigitalOut.h"
#import "ASTUtilities.h"

#define kAlpha       ((trial.validTrial) ? 10.0 : 20.0)
#define kBeta        2.0


@implementation ASTFixoffState

- (void)stateAction {
//    float prob100, oriChangeDeg;
//    LLFixTarget *targetSpot;

//    [task.stimuli fixSpotOff];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:ASTTooFastMSKey]];
//    [task playSoundNamed:kFixOffSound];
    
    // Here we instruct the fake monkey to respond, using appropriate psychophysics.
//    if ((rand() % 100) < kFAProb * 100.0) {                     // Force some fake monkey false alarms
//        targetSpot = (!trial.nonTargetTrial) ? task.stimuli.nonTargetSpot : task.stimuli.targetSpot;  // wrong target
//        [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetSpot.azimuthDeg, targetSpot.elevationDeg)];
//    }
//    else {
//        oriChangeDeg = fabs(trial.trialSide[trial.correctLoc].oriChangeDeg);
//        if (oriChangeDeg == 0) {                                    // always correct on a non-target
//            oriChangeDeg = 90.0;
//        }
//        prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(oriChangeDeg / alpha) * kBeta)));
//        if ((rand() % 100) < prob100) {
//            targetSpot = (trial.nonTargetTrial) ? task.stimuli.nonTargetSpot : task.stimuli.targetSpot;
//            [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetSpot.azimuthDeg, targetSpot.elevationDeg)];
//        }
//    }
}

- (NSString *)name;
{
    return @"ASTFixoff";
}

- (LLState *)nextState {
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:ASTFixateKey]) {
        if (![ASTUtilities inWindow:fixWindow]) {
            eotCode = kEOTBroke;
            return [task.stateSystem stateNamed:@"ASTEndtrial"];
        }
    }
    else if (keyCode != -1) {
        //eotCode = kEOTWrong;
        eotCode = kEOTBroke;
        return [task.stateSystem stateNamed:@"ASTEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"ASTReact"];
    }
    else {
        return nil;
    }
}

@end
