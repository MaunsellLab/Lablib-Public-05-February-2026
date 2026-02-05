//
//  VFStarttrialState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VFStarttrialState.h"
#import "VFUtilities.h"
#import "VF.h"

@implementation VFStarttrialState

- (void)stateAction;
{
    long lValue;
    
    eotCode = -1;
    trialCounter++;
    
// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputTrialStartWithData:trialCounter];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"spikeZero" withData:&lValue];
    
// Restart data collection immediately after declaring the zerotimes

    [task.dataController setDataEnabled:@YES];
    [task.dataDoc putEvent:@"mappingGabor" withData:(Ptr)[[task.stimuli mappingGabor] gaborData]];
}

- (NSString *)name {

    return @"VFStarttrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"Endtrial"];
    }
    return [task.stateSystem stateNamed:@"VFFixon"];
}

@end
