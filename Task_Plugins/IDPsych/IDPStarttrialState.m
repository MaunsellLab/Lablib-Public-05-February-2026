//
// IDPStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPStarttrialState.h"
#import "IDPUtilities.h"
#import "IDP.h"
#import <Lablib/LLGabor.h>

@implementation IDPStarttrialState

- (void)stateAction;
{
    EyeWindowData respWindowData;
    
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataController logEntry:[NSString stringWithFormat:@"IDPsych trial %ld", task.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];

    task.trialCounter = task.trialCounter + 1;
    long trialCounter = task.trialCounter;
    task.keyCode = 0;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    [task.behaveMonitor startTrial:task.trial.baseDurMS];
    task.stimuli.trialStartTimeS = task.behaveMonitor.trialStartDayTimeS;
    for (LocType index = 0; index < kNumLocations; index++) {
        LLEyeWindow *theWindow = task.respWindows[index];
        LLRandomDots *theDots = task.stimuli.dots[index];
        [theWindow setAzimuthDeg:theDots.azimuthDeg elevationDeg:theDots.elevationDeg];
        [theWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kIDPRespWindowWidthDegKey] / 2.0];
        respWindowData.index = index;
        respWindowData.windowDeg = theWindow.rectDeg;
        respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];
        [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    }
    LLRandomDots *changeDots = task.stimuli.dots[task.trial.changeLoc];
    [task.dataDoc putEvent:@"randomDots" withData:(Ptr)[changeDots dotsData]];
    long lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.digitalOut outputTrialStartWithData:trialCounter];
}

- (NSString *)name;
{
    return @"IDPStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"IDPEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"IDPFixon"];
    }
    else {
        return nil;
    }
}

@end
