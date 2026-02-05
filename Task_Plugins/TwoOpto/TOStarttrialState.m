//
// TOStarttrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TOStarttrialState.h"
#import "TOUtilities.h"

@implementation TOStarttrialState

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
    [task.dataController logEntry:[NSString stringWithFormat:@"TO trial %ld", task.trialCounter]];
    long lValue = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.digitalOut outputTrialStartWithData:task.trialCounter];

    // Restart data collection immediately after declaring the zerotimes
    [task.dataController enableDevices];
    [task.dataController enableData];
    [task.behaveMonitor startTrial:task.trial.preStimMS];
    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    TrialDesc theTrial = task.trial;
    [task.dataDoc putEvent:@"trial" withData:&theTrial];
    [task.dataDoc putEvent:@"contrastPC" withData:(void *)&theTrial.contrastPC];
    BlockStatus bStatus = task.blockStatus;
    [task.dataDoc putEvent:@"blockStatus" withData:&bStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:&bStatus];
}

- (NSString *)name;
{
    return @"TOStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return  [task.stateSystem stateNamed:@"TOEndtrial"];
    }
    else if (task.behaveMonitor.state == kBehaveStateReady) {
        return [task.stateSystem stateNamed:@"TOReady"];
    }
    return nil;
}

@end
