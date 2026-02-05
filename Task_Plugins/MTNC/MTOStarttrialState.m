//
// MTOStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOStarttrialState.h"
#import "MTOUtilities.h"
#import "MTO.h"
#import <Lablib/LLGabor.h>

@implementation MTOStarttrialState

- (void)stateAction;
{
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];

    [task.dataController logEntry:[NSString stringWithFormat:@"MTNC trial %ld", task.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];

    task.trialCounter = task.trialCounter + 1;
    long trialCounter = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = task.behaveMonitor.trialStartDayTimeS;
    float respWindowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTORespWindowWidthDegKey];
    for (LocType index = 0; index < kNumLocations; index++) {
        LLEyeWindow *theWindow = task.respWindows[index];
        NSPoint aziEleDeg = [MTOUtilities gaborAziEleDeg:index];
        [theWindow setAzimuthDeg:aziEleDeg.x elevationDeg:aziEleDeg.y];
        [theWindow setRadiusDeg:respWindowWidthDeg / 2.0];
        theWindow.color = (index == task.trial.targetLoc) ? 
        [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0] :
                    [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
        EyeWindowData respWindowData = ((LLEyeWindow *)task.respWindows[index]).data;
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
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    NSArray *names = [NSArray arrayWithObjects:@"instructTrial", @"catchTrial", nil];
    float data[] = {trial.instructTrial, trial.catchTrial};
    [task.digitalOut outputEventNames:names withData:data];
}

- (NSString *)name;
{
    return @"MTOStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"MTOEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"MTOFixon"];
    }
    else {
        return nil;
    }
}

@end
