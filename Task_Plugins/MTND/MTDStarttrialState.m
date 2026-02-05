//
// MTDStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDStarttrialState.h"
#import "MTDUtilities.h"
#import "MTD.h"
#import <Lablib/LLGabor.h>

@implementation MTDStarttrialState

- (void)stateAction;
{
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];

    [task.dataController logEntry:[NSString stringWithFormat:@"MTND trial %ld", task.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];

    task.trialCounter = task.trialCounter + 1;
    long trialCounter = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    long settingsCode = [task.defaults integerForKey:[NSString stringWithFormat:@"%@SettingsCode", task.prefix]];
    [task.dataDoc putEvent:@"settingsCode" withData:&settingsCode];
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = task.behaveMonitor.trialStartDayTimeS;
    float azimuthDeg = [task.defaults floatForKey:kMTDTaskAzimuthDegKey];
    float elevationDeg = [task.defaults floatForKey:kMTDTaskElevationDegKey];
    [task.respWindow setAzimuthDeg:azimuthDeg elevationDeg:elevationDeg];
    [task.respWindow setRadiusDeg:[task.defaults floatForKey:kMTDRespWindowWidthDegKey] / 2.0];
    EyeWindowData respWindowData = task.respWindow.data;
    [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    LLGabor *gabor = task.stimuli.gabors[kTaskGabor];
    [task.dataDoc putEvent:@"taskGabor" withData:(Ptr)[gabor gaborData]];
    gabor = task.stimuli.gabors[kRFGabor0];
    [task.dataDoc putEvent:@"rfGabor" withData:(Ptr)[gabor gaborData]];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    long lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    NSArray *names = [NSArray arrayWithObjects:@"instructTrial", @"catchTrial", nil];
    float data[] = {trial.instructTrial, trial.catchTrial};
    [task.digitalOut outputEventNames:names withData:data];
}

- (NSString *)name;
{
    return @"MTDStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"MTDEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"MTDFixon"];
    }
    else {
        return nil;
    }
}

@end
