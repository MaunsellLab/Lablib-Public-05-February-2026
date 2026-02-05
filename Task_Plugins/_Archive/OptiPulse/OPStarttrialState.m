//
//  OPStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPStarttrialState.h"
#import "OPUtilities.h"

@implementation OPStarttrialState

- (void)stateAction;
{
    long lValue;

    eotCode = task.keyCode = -1;
    task.trialCounter++;
    
// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];
    lValue = task.trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&lValue];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.digitalOut outputEventName:@"trialStart" withData:task.trialCounter sleepInUS:kLLDigitalSleepUS];
    [task.digitalOut outputEventName:@"taskCode" withData:[task.digitalOut dataForTaskName:[task className]]];
    [task.digitalOut outputEventName:@"optoDelay" withData:trial.delayMS + 10000];

// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController setDataEnabled:@YES];
    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&trial];
    [task.dataDoc putEvent:@"visualStimValue" withData:&trial.visualStimValue];
    [task.dataDoc putEvent:@"powerMW" withData:&trial.powerMW];
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[OPUtilities getStimSetting]];
}

- (NSString *)name {

    return @"OPStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    else if ([[NSUserDefaults standardUserDefaults] boolForKey:kOPDoFreeRunKey]) {
        return [task.stateSystem stateNamed:@"OPLeverDown"];
    }
    else if (task.leverDown && [[NSUserDefaults standardUserDefaults] integerForKey:kOPWaitIfBlockedKey]) {
        return [task.stateSystem stateNamed:@"OPBlocked"];
    }
    else {
    return [task.stateSystem stateNamed:@"OPWaitLeverDown"];;
    }
}

@end
