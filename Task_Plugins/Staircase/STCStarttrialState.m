//
// STCStarttrialState.m
//
// Copyright 2018-2026 All rights reserved.
//

#import "STCStarttrialState.h"
#import "STCUtilities.h"

@implementation STCStarttrialState

- (void)stateAction;
{
    long lValue;

    eotCode = -1;
    task.trialCounter++;
    [task.dataController shutter:kShutterOpen];

// Stop data collection before this block of events, and force all the data to be read by collectorTimer
    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataController logEntry:[NSString stringWithFormat:@"STC trial %ld", task.trialCounter]];
    lValue = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.digitalOut outputTrialStartWithData:task.trialCounter];

// Restart data collection immediately after declaring the zerotimes. This starts the lab I/O sampling
    
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.behaveMonitor startTrial:STCTrial.preStimMS];
    [task.synthDataDevice doLeverDown];                         // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&STCTrial];
    [task.dataDoc putEvent:@"contrastPC" withData:(void *)&STCTrial.contrastPC];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
}

- (NSString *)name;
{
    return @"STCStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"STCEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"STCReady"];
    }
    else {
        return nil;
    }
}

@end
