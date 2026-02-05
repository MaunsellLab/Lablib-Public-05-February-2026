//
//  TPStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPStarttrialState.h"
#import "TPUtilities.h"

@implementation TPStarttrialState

- (void)stateAction;
{
    long lValue;

    eotCode = keyCode = -1;
    trialCounter++;

// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions

// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController setDataEnabled:@YES];

    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&trial];

    [task.dataDoc putEvent:@"primaryStimValue" withData:(void *)&trial.primaryStimValue];
    [task.dataDoc putEvent:@"probeTrial" withData:(void *)&trial.probeTrial];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:(void *)&blockStatus];
}

- (NSString *)name {

    return @"TPStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"TPEndtrial"];;
    }
    else if (task.leverDown && [[NSUserDefaults standardUserDefaults] integerForKey:kTPWaitIfBlockedKey]) {
        return [task.stateSystem stateNamed:@"TPBlocked"];
    }
    else {
        return [task.stateSystem stateNamed:@"TPWaitLeverDown"];;
    }
}

@end
