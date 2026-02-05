//
// DRFStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFStarttrialState.h"
#import "DRFUtilities.h"
#import "DRF.h"
#import <Lablib/LLSystemUtil.h>

@implementation DRFStarttrialState

- (void)stateAction;
{
    long lValue;
    
    trialCounter++;
    
    // Prepare structures describing the response window;
    [task.eyeCalibrator nextCalibrationPosition];
    [task.stimController setScaleOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    [task.stimuli makeStimuli:task.trial];

    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    [task.behaveMonitor startTrial:-1];
    task.stimuli.trialStartTimeS = [LLSystemUtil getTimeS];
    [task.dataDoc putEvent:@"mappingDots" withData:(Ptr)[task.stimuli.mappingDots dotsData]];
    TrialDesc trial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
}

- (NSString *)name;
{
    return @"DRFStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"DRFEndtrial"];
    }
    else if (task.behaveMonitor.state > kBehaveStateBlocked) {
        return [task.stateSystem stateNamed:@"DRFFixon"];
    }
    else {
        return nil;
    }
}

@end
