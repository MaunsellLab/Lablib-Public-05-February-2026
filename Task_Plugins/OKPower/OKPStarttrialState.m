//
// OKPStarttrialState.m
// OKPower
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKPStarttrialState.h"
#import "OKPUtilities.h"

@implementation OKPStarttrialState

- (void)stateAction;
{
    task.trialCounter++;
    
// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController stopDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    trial.serialNumber = task.trialCounter;
    [task.dataController logEntry:[NSString stringWithFormat:@"OKP trial %ld", task.trialCounter]];
    [task.dataDoc putEvent:@"trialStart" withData:&trial.serialNumber];
    long lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.digitalOut outputTrialStartWithData:trial.serialNumber];

// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController startDevices];
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.behaveMonitor startTrial:trial.preStimMS];
    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&trial];
    [task.dataDoc putEvent:@"visualStimValue" withData:&trial.visualStimValue];
    [task.dataDoc putEvent:@"gabor" withData:(Ptr)[task.stimuli.gabor gaborData]];
    [task.dataDoc putEvent:@"meanPowerMW" withData:&trial.meanPowerMW];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OKPUtilities getStimSetting]];
    lValue = trial.gaborStartFrame * 1000.0 / task.stimController.frameRateHz +
                                    [task.stimController delayForElevationDeg:task.stimuli.gabor.elevationDeg];
    [task.dataDoc putEvent:@"zeroOptoFromPhotoDiode" withData:&lValue];
    [task.dataDoc putEvent:@"optoStepTimesMS" withData:(Ptr)[profile.pulseTimesMS bytes]
                                                            count:[profile.pulseTimesMS length] / sizeof(long)];
    [task.dataDoc putEvent:@"optoStepPowerMW" withData:(Ptr)[profile.pulsePowersMW bytes]
                                                            count:[profile.pulsePowersMW length] / sizeof(float)];
}

- (NSString *)name {

    return @"OKPStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"OKPEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OKPStartStimulus"];
    }
    else {
        return nil;
    }
}

@end
