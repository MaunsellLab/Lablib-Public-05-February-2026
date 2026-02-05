//
//  MTCStarttrialState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCStarttrialState.h"
#import "MTCUtilities.h"
#import "MTC.h"
#import <Lablib/LLGabor.h>

@implementation MTCStarttrialState

- (void)stateAction;
{
    EyeWindowData respWindowData;
    
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];

    [task.dataController logEntry:[NSString stringWithFormat:@"MTCAN trial %ld", task.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];

    task.trialCounter = task.trialCounter + 1;;
    long trialCounter = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = task.behaveMonitor.trialStartDayTimeS;
    for (LocType index = 0; index < kNumLocations; index++) {
        LLEyeWindow *theWindow = task.respWindows[index];
        NSPoint aziEleDeg = [MTCUtilities gaborAziEleDeg:index];
        [theWindow setAzimuthDeg:aziEleDeg.x elevationDeg:aziEleDeg.y];
        [theWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kMTCRespWindowWidthDegKey]];
        respWindowData.index = index;
        respWindowData.windowDeg = theWindow.rectDeg;
        respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];
        [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    }
    LLGabor *respGabor = task.stimuli.taskGabors[task.trial.attendLoc];
    [task.dataDoc putEvent:@"taskGabor" withData:(Ptr)[respGabor gaborData]];
    long lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [task.dataController setDataEnabled:@YES];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    [task.digitalOut outputEventName:@"instructTrial" withData:trial.instructTrial];
    [task.digitalOut outputEventName:@"catchTrial" withData:trial.catchTrial];
}

- (NSString *)name;
{
    return @"MTCStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"MTCEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"MTCFixon"];
    }
    else {
        return nil;
    }
}

@end
