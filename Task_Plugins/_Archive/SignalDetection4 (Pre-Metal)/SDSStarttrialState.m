//
//  SDSStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSStarttrialState.h"
#import "SDSUtilities.h"

@implementation SDSStarttrialState

- (void)stateAction;
{
    long lValue, respLoc; 
    float oldEleDeg, oldAziDeg;
    LLGabor *gabors[kLocations];
    LLFixTarget *targetSpot, *cueSpot;
    FixWindowData fixWindowData, targetWindowData, nonTargetWindowData;
    
    eotCode = keyCode = -1;
    trialCounter++;
    
// Prepare structures describing the fixation and response windows;
    
//    [task.eyeCalibrator setFixAzimuthDeg:task.task.stimuli.fixSpot.azimuthDeg elevationDeg:task.task.stimuli.fixSpot.elevationDeg];
    fixWindowData.index = [task.eyeCalibrator nextCalibrationPosition];
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];            // keep synth data on offset fixation

// fixWindow is not being updated

    fixWindowData.windowDeg = fixWindow.rectDeg;
    fixWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:fixWindowData.windowDeg];
    [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSFixWindowWidthDegKey]];

    gabors[kAttend0] = [task.stimuli gabor0];
    gabors[kAttend1] = [task.stimuli gabor1];
    respLoc = (trial.validTrial) ? trial.attendLoc : 1 - attendLoc;

    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSRandomTargetSpotsKey]) {
        if (rand() % 2) {
            oldAziDeg = [task.stimuli targetSpot].azimuthDeg;
            oldEleDeg = [task.stimuli targetSpot].elevationDeg;
            [task.stimuli targetSpot].azimuthDeg = [task.stimuli nonTargetSpot].azimuthDeg;
            [task.stimuli targetSpot].elevationDeg = [task.stimuli nonTargetSpot].elevationDeg;
            [task.stimuli nonTargetSpot].azimuthDeg = oldAziDeg;
            [task.stimuli nonTargetSpot].elevationDeg = oldEleDeg;
        }
    }

    cueSpot = [task.stimuli cueSpot];
    if (respLoc == 0) {
        [cueSpot setAzimuthDeg:[task.stimuli gabor0].azimuthDeg elevationDeg:[task.stimuli gabor0].elevationDeg];
        if (!trial.nonTargetTrial){
            cueSpot.foreColor = [task.stimuli targetSpot].foreColor;
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                            floatForKey:kSDSTargetCueAlphaKey]];
        }
        else{
            cueSpot.foreColor = [task.stimuli nonTargetSpot].foreColor ;
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                            floatForKey:kSDSNonTargetCueAlphaKey]];
        }
    }
    else {
        [cueSpot setAzimuthDeg:[task.stimuli gabor1].azimuthDeg elevationDeg:[task.stimuli gabor1].elevationDeg];
        if (!trial.nonTargetTrial){
            cueSpot.foreColor = [task.stimuli targetSpot].foreColor;
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                            floatForKey:kSDSTargetCueAlphaKey]];
        }
        else{
            cueSpot.foreColor = [task.stimuli nonTargetSpot].foreColor;
            cueSpot.foreColor = [cueSpot.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                            floatForKey:kSDSNonTargetCueAlphaKey]];
        }
    }
    
    targetSpot = [task.stimuli targetSpot];
    [targetWindow setAzimuthDeg:targetSpot.azimuthDeg elevationDeg:targetSpot.elevationDeg];
    [targetWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSRespWindowWidthDegKey]];
    targetWindowData.index = 0;
    targetWindowData.windowDeg = targetWindow.rectDeg;
    targetWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:targetWindowData.windowDeg];

    targetSpot = [task.stimuli nonTargetSpot];
    [nonTargetWindow setAzimuthDeg:targetSpot.azimuthDeg elevationDeg:targetSpot.elevationDeg];
    [nonTargetWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSRespWindowWidthDegKey]];
    nonTargetWindowData.index = 1;
    nonTargetWindowData.windowDeg = nonTargetWindow.rectDeg;
    nonTargetWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:nonTargetWindowData.windowDeg];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
//    [digitalOut outputEvent:kTrialStartDigitOutCode withData:trialCounter];
    [stimTrainDevice outputDigitalEvent:kTrialStartDigitOutCode withData:trialCounter];

    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    
// Restart data collection immediately after declaring the zerotimes
    
    //LLEyeCalibrationData *cal = [[task eyeCalibrator] calibrationDataForEye:kLeftEye];
    //NSLog(@"m11: %f", cal->calibration.m11);
    
    [task.dataController setDataEnabled:@YES];
    [task.dataDoc putEvent:@"eyeLeftCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kLeftEye]];
    [task.dataDoc putEvent:@"eyeRightCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kRightEye]];
    [task.dataDoc putEvent:@"eyeWindow" withData:&fixWindowData];
//    [[task dataDoc] putEvent:@"responseWindow" withData:&respWindowData];
    [task.dataDoc putEvent:@"targetWindow" withData:&targetWindowData];
    [task.dataDoc putEvent:@"nonTargetWindow" withData:&nonTargetWindowData];
}


- (NSString *)name {

    return @"SDSStarttrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"SDSEndtrial"];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey] && [SDSUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"SDSBlocked"];
    }
    else {
        return [task.stateSystem stateNamed:@"SDSFixon"];
    } 
}


@end
