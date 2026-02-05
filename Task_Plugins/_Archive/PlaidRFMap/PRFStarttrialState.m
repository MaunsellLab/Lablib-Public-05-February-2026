//
// PRFStarttrialState.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFStarttrialState.h"

@implementation PRFStarttrialState

- (void)stateAction;
{
    long lValue;

    eotCode = kEOTCorrect;
    task.trialCounter++;

    // Stop data collection before this block of events, and force all the data to be readcollectorTimer

    [task.dataController disableData];
    [task.dataController disableDevices];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    lValue = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    [task.digitalOut outputEventName:@"trialStart" withData:task.trialCounter];
    [task.digitalOut outputTaskAndSettings];
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    [task.dataController enableDevices];  // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableData];
}

- (NSString *)name;
{
    return @"PRFStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"Endtrial"];
    }
    return [task.stateSystem stateNamed:@"PRFPrestim"];
}

@end
