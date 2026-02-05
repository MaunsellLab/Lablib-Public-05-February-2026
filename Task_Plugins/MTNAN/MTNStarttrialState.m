//
//  MTNStarttrialState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTNStarttrialState.h"
#import "MTNUtilities.h"
#import "MTN.h"
#import <Lablib/LLGabor.h>

@implementation MTNStarttrialState

- (void)stateAction;
{
    EyeWindowData respWindowData;
    
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];

    [task.dataController logEntry:[NSString stringWithFormat:@"MTNAN trial %ld", task.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];

    task.trialCounter = task.trialCounter + 1;;
    long trialCounter = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = task.behaveMonitor.trialStartDayTimeS;
    float respWindowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTNRespWindowWidthDegKey];
    for (LocType index = 0; index < kNumLocations; index++) {
        LLEyeWindow *theWindow = task.respWindows[index];
        NSPoint aziEleDeg = [MTNUtilities gaborAziEleDeg:index];
        [theWindow setAzimuthDeg:aziEleDeg.x elevationDeg:aziEleDeg.y];
        [theWindow setWidthAndHeightDeg:respWindowWidthDeg];
        respWindowData.index = index;
        respWindowData.windowDeg = theWindow.rectDeg;
        respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];
        [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    }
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
    [task.dataController setDataEnabled:@YES];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    NSArray *names = [NSArray arrayWithObjects:@"instructTrial", @"catchTrial", nil];
    float data[] = {trial.instructTrial, trial.catchTrial};
    [task.digitalOut outputEventNames:names withData:data];
}

- (NSString *)name;
{
    return @"MTNStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"MTNEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"MTNFixon"];
    }
    else {
        return nil;
    }
}

@end
