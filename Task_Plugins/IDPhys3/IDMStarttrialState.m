//
// IDMStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDM.h"
#import "IDMStarttrialState.h"
#import "IDMUtilities.h"
#import "IDMLocBias.h"
#import <Lablib/LLRDK.h>

@implementation IDMStarttrialState

- (void)stateAction;
{
    // Prepare structures describing the response window;
    // Stop data collection before this block of events, and force all the data to be read.
    [IDMTask.dataController disableData];
    [IDMTask.dataController disableDevices];
    [IDMTask.dataController readDataFromDevices];        // flush data buffers
    [IDMTask.collectorTimer fire];
    [IDMTask.dataController logEntry:[NSString stringWithFormat:@"IDPhys3 trial %ld", IDMTask.trialCounter]];

    // set eye calibration position before behaveMonitor startTrial or stimController setScaleOffsetDeg
    // also, the nextCalibrationPosition must be settled before making the movie in makeStimuli
    [IDMTask.eyeCalibrator nextCalibrationPosition];
    [IDMTask.stimController setScaleOffsetDeg:IDMTask.eyeCalibrator.calibrationOffsetPointDeg];
    
    [IDMTask.stimuli makeStimuli:IDMTask.trial];
    long trialCounter = IDMTask.trialCounter = IDMTask.trialCounter + 1;
    [IDMTask.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    TrialDesc trial = IDMTask.trial;
    [IDMTask.dataDoc putEvent:@"trial" withData:&trial];
    [IDMTask.dataDoc putEvent:@"blockStatus" withData:(void *)IDMTask.pBS];
    float RFBias = [IDMTask.locBias RFBias];
    [IDMTask.dataDoc putEvent:@"RFBias" withData:&RFBias];
    [IDMTask.behaveMonitor startTrial:IDMTask.trial.preStepMS + IDMTask.trial.stepMS + IDMTask.trial.targetDelayMS];
    IDMTask.stimuli.trialStartTimeS = IDMTask.behaveMonitor.trialStartDayTimeS;
    for (DotsSide d = kRFDots; d < kNumSides; d++) {
        LLEyeWindow *theWindow = IDMTask.respWindows[d];
        [theWindow setRadiusDeg:[IDMTask.defaults floatForKey:kIDMRespWindowWidthDegKey] / 2.0];
        LLRDK *theDots = IDMTask.stimuli.dots[d];
        [theWindow setAzimuthDeg:theDots.azimuthDeg elevationDeg:theDots.elevationDeg];
        if (d == IDMTask.trial.changeSide) {
            theWindow.color = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
        }
        else {
            theWindow.color = [NSColor colorWithDeviceRed:0.95 green:0.55 blue:0.50 alpha:1.0];
        }
        EyeWindowData respWindowData = theWindow.data;
        [IDMTask.dataDoc putEvent:@"responseWindow" withData:&respWindowData];
        [IDMTask.dataDoc putEvent:@"randomDots" withData:[IDMTask.stimuli.dots[d] dotsData]];
    }
    long lValue = 0;
    [IDMTask.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [IDMTask.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [IDMTask.dataController enableDevices];
    [IDMTask.dataController enableData];
    [IDMTask.digitalOut outputTrialStartWithData:trialCounter];
}

- (NSString *)name;
{
    return @"IDMStarttrial";
}

- (LLState *)nextState;
{
    if (IDMTask.mode == kTaskIdle || IDMTask.behaveMonitor.state == kBehaveStateDone) {
        return  [IDMTask.stateSystem stateNamed:@"IDMEndtrial"];
    }
    else if (IDMTask.behaveMonitor.state > kBehaveStateBlocked) {
        return [IDMTask.stateSystem stateNamed:@"IDMFixon"];
    }
    else {
        return nil;
    }
}

@end
