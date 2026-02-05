//
//  MSStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSStarttrialState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

@implementation MSStarttrialState

- (void)stateAction;
{
    long lValue;
    FixWindowData fixWindowData, respWindowData;
    
    eotCode = keyCode = -1;
    trialCounter++;
    
// Prepare structures describing the fixation and response windows;
    fixWindowData.index = task.eyeCalibrator.nextCalibrationPosition;
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];            // keep synth data on offset fixation

// fixWindow is not being updated

    fixWindowData.windowDeg = fixWindow.rectDeg;
    [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MSFixWindowWidthDegKey]];
    fixWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:fixWindowData.windowDeg];

    [respWindow setAzimuthDeg:trial.azimuthDeg elevationDeg:trial.elevationDeg];
    [respWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MSRespWindowWidthDegKey]];
    respWindowData.index = trial.positionIndex;
    respWindowData.windowDeg = respWindow.rectDeg;
    respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [digitalOut outputEvent:kMemorySaccadeDigitOutCode withData:kMemorySaccadeDigitOutCode+1];
    [digitalOut outputEvent:kTrialStartDigitOutCode withData:trialCounter];
    
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    
// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController setDataEnabled:@YES];
    [task.dataDoc putEvent:@"eyeLeftCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kLeftEye]];
    [task.dataDoc putEvent:@"eyeRightCalibration" withData:[task.eyeCalibrator calibrationDataForEye:kRightEye]];
    [task.dataDoc putEvent:@"eyeWindow" withData:&fixWindowData];
    [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
}

- (NSString *)name;
{
    return @"MSStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:MSFixateKey] && [MSUtilities inWindow:fixWindow]) {
        return [task.stateSystem stateNamed:@"MSBlocked"];
    }
    else {
        return [task.stateSystem stateNamed:@"MSFixon"];
    }
    
}

@end
