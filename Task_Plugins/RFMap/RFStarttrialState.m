//
// RFStarttrialState.m
// RFMap task
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFStarttrialState.h"
#import "RFUtilities.h"
@implementation RFStarttrialState

- (void)stateAction
{
    EyeWindowData fixWindowData;

    [[stimuli fixSpot] setAzimuthDeg:0.0 elevationDeg:0.0];
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    fixWindowData.index = 0;
    fixWindowData.windowDeg = fixWindow.rectDeg;
    fixWindowData.windowUnits = [task.eyeCalibrator unitRectFromDegRect:fixWindowData.windowDeg];

    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];
    [task.collectorTimer fire];
    long lValue = 0;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    [task.behaveMonitor startTrial:[[NSUserDefaults standardUserDefaults] integerForKey:kRFFixateMSKey]];
    lValue = kAIPeriodMS;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];
    lValue = kTimestampTickMS;
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.dataDoc putEvent:@"stimulusType" withData:&stimulusType];
}

- (NSString *)name;
{
    return @"RFStartTrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"RFEndTrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"RFFixon"];
    }
    else {
        return nil;
    }
}

@end
