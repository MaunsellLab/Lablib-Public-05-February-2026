//
// OMStarttrialState.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "OMStarttrialState.h"
#import "OMUtilities.h"

@implementation OMStarttrialState

- (void)stateAction;
{
    eotCode = -1;
    task.trialCounter++;
    [task.dataController shutter:kShutterOpen];

// Stop data collection before this block of events, and force all the data to be read by collectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataController logEntry:[NSString stringWithFormat:@"OM trial %ld", task.trialCounter]];
    long lValue = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.digitalOut outputTrialStartWithData:task.trialCounter];

// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.behaveMonitor startTrial:trial.preStimMS];
    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&trial];
    [task.dataDoc putEvent:@"contrastPC" withData:(void *)&trial.contrastPC];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:(void *)&blockStatus];
}

- (NSString *)name {

    return @"OMStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"OMEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"OMReady"];
    }
    return nil;
}

@end
