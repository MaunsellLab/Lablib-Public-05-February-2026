//
// ABStartStimState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "ABStartStimState.h"
#import "ABUtilities.h"
#import "AB.h"
#import <Lablib/LLGabor.h>

@implementation ABStartStimState

- (void)stateAction;
{
    if (abTask.pBS->blocksDone >= abTask.pBS->blockLimit) {
        abTask.mode = kTaskIdle;
        return;
    }
    TrialDesc trial = [abTask.stimuli nextTrial];
    abTask.trial = trial;
    NSLog(@"ABStartStimState STARTING trial of type %d delay %ld", trial.type, trial.delayIndex);
    // Stop data collection before this block of events, and force all the data to be readcollectorTimer
    [abTask.dataController disableData];
    [abTask.dataController disableDevices];
    [abTask.dataController readDataFromDevices];        // flush data buffers
    [abTask.collectorTimer fire];
    [abTask.dataController logEntry:[NSString stringWithFormat:@"Blink trial %ld", abTask.trialCounter]];

    abTask.trialCounter = abTask.trialCounter + 1;
    long trialCounter = abTask.trialCounter;
    [abTask.dataDoc putEvent:@"trialStart" withData:&trialCounter];
    [abTask.dataDoc putEvent:@"blockStatus" withData:(void *)abTask.pBS];
    long settingsCode = [abTask.defaults integerForKey:[NSString stringWithFormat:@"%@SettingsCode", abTask.prefix]];
    [abTask.dataDoc putEvent:@"settingsCode" withData:&settingsCode];
    [abTask.behaveMonitor startTrial:5000];
    abTask.stimuli.trialStartTimeS = abTask.behaveMonitor.trialStartDayTimeS;
    [abTask.dataDoc putEvent:@"trial" withData:&trial];
    long lValue = 0;
    [abTask.dataDoc putEvent:@"sampleZero" withData:&lValue];    // for now, it has no practical functions
    [abTask.dataDoc putEvent:@"spikeZero" withData:&lValue];

    // Restart data collection immediately after declaring the zerotimes
    [abTask.dataController enableDevices];
    [abTask.dataController enableData];
    [abTask.stimuli startStimuli];
}

- (NSString *)name;
{
    return @"ABStartStim";
}

- (LLState *)nextState;
{
    if (abTask.mode == kTaskIdle || abTask.stimuli.trialDone) {
        return  [abTask.stateSystem stateNamed:@"ABEndtrial"];
    }
    else {
        return nil;
    }
}

@end
