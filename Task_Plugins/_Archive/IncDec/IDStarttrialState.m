//
//  IDStarttrialState.m
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDStarttrialState.h"
#import "IDUtilities.h"
#import "ID.h"

@implementation IDStarttrialState

- (void)stateAction;
{
    long lValue;

    eotCode = -1;
    trialCounter++;
    
// Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [task.dataController setDataEnabled:@NO];
    [task.dataController readDataFromDevices];        // flush data buffers
    [task.collectorTimer fire];

// Restart data collection immediately after declaring the zerotimes
    
    [task.dataController setDataEnabled:@YES];
    lValue = trialCounter;
    [task.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [task.digitalOut outputEventName:@"trialStart" withData:lValue sleepInUS:kLLDigitalSleepUS];
    [task.digitalOut outputEventName:@"taskCode" withData:[task.digitalOut dataForTaskName:[task className]]];
    [task.synthDataDevice doLeverDown];                       // request synthetic lever down
    [task.dataDoc putEvent:@"trial" withData:&trial];
    lValue = 0;
    [task.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.dataDoc putEvent:@"stimSetting" withData:(void *)&blockStatus];
}

- (NSString *)name {

    return @"IDStarttrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return  [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    else if (task.leverDown && [[NSUserDefaults standardUserDefaults] integerForKey:kIDWaitIfBlockedKey]) {
        return [task.stateSystem stateNamed:@"IDBlocked"];
    }
    else if ([[NSUserDefaults standardUserDefaults] boolForKey:kIDDoFreeRunKey]) {
        return [task.stateSystem stateNamed:@"IDLeverDown"];
    }
    else {
        return [task.stateSystem stateNamed:@"IDWaitLeverDown"];
    }
}

@end
