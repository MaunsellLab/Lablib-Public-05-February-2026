//
// OTStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OTStarttrialState.h"
#import "OTUtilities.h"

@implementation OTStarttrialState

- (void)stateAction;
{
    OTTask.AODone = YES;                                // default to no wait for AO
    OTTask.trialCounter++;

    // Stop data collection before this block of events, and force all the data to be read by collectorTimer
    [OTTask.dataController disableData];
    [OTTask.dataController disableDevices];
    [OTTask.dataController readDataFromDevices];        // flush data buffers
    [OTTask.collectorTimer fire];
    [OTTask.dataController logEntry:[NSString stringWithFormat:@"OT trial %ld", OTTask.trialCounter]];
    long lValue = OTTask.trialCounter;
    [OTTask.dataDoc putEvent:@"trialStart" withData:&lValue];
    lValue = 0;
    [OTTask.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [OTTask.digitalOut outputTrialStartWithData:OTTask.trialCounter];

    // Restart data collection immediately after declaring the zerotimes
    [OTTask.dataController enableDevices];
    [OTTask.dataController enableData];
    [OTTask.behaveMonitor startTrial:OTTask.pT->preStimMS];
    [OTTask.synthDataDevice doLeverDown];                       // request synthetic lever down
    [OTTask.dataDoc putEvent:@"trial" withData:OTTask.pT];
    [OTTask.dataDoc putEvent:@"contrastPC" withData:(void *)&OTTask.pT->contrastPC];
    [OTTask.dataDoc putEvent:@"blockStatus" withData:(void *)OTTask.pBS];
    [OTTask.dataDoc putEvent:@"stimSetting" withData:(void *)OTTask.pBS];
    [OTTask.dataDoc putEvent:@"optoTrainData" withData:[OTTask.stimuli trainData]];
}

- (NSString *)name;
{
    return @"OTStarttrial";
}

- (LLState *)nextState;
{
    if (OTTask.mode == kTaskIdle || OTTask.behaveMonitor.state == kBehaveStateDone) {
        return [OTTask.stateSystem stateNamed:@"OTEndtrial"];
    }
    else if (OTTask.behaveMonitor.state == kBehaveStateReady) {
        return [OTTask.stateSystem stateNamed:@"OTReady"];
    }
    return nil;
}

@end
