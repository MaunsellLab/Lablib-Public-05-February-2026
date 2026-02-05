//
// GRFStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFStarttrialState.h"
#import "GRFUtilities.h"
#import "GRF.h"
#import <Lablib/LLSystemUtil.h>

@implementation GRFStarttrialState

- (void)stateAction;
{
    long lValue;
    EyeWindowData respWindowData;
    
    trialCounter++;
    
// Prepare structures describing the response window
    
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    [task.respWindow setAzimuthDeg:[task.stimuli taskGabor].azimuthDeg elevationDeg:[task.stimuli taskGabor].elevationDeg];
    [task.respWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kGRFRespWindowWidthDegKey] / 2.0];
    respWindowData.index = 0;
    respWindowData.windowDeg = task.respWindow.rectDeg;
    respWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:respWindowData.windowDeg];

    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    [task.behaveMonitor startTrial:task.trial.targetOnTimeMS];
    task.stimuli.trialStartTimeS = [LLSystemUtil getTimeS];
    [task.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
    [task.dataDoc putEvent:@"taskGabor" withData:(Ptr)[[task.stimuli taskGabor] gaborData]];
    [task.dataDoc putEvent:@"mappingGabor0" withData:(Ptr)[[task.stimuli mappingGabor0] gaborData]];
    [task.dataDoc putEvent:@"mappingGabor1" withData:(Ptr)[[task.stimuli mappingGabor1] gaborData]];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.digitalOut outputEventName:@"instructTrial" withData:trial.instructTrial];
    [task.digitalOut outputEventName:@"catchTrial" withData:trial.catchTrial];
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
}

- (NSString *)name;
{
    return @"GRFStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"GRFEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"GRFFixon"];
    }
    else {
        return nil;
    }
}

@end
