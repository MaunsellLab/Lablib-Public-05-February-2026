//
// DRFIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFIntertrialState.h"
#import "DRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation DRFIntertrialState

- (void)dumpTrial;
{
    NSLog(@"\npreStimMS");
    NSLog(@"%ld\n", task.trial.preStimMS);
}

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.intertrialMS];
    [DRFUtilities updateBlockStatus];
    if (task.mapStimTable.blockStatus.blocksDone >= task.mapStimTable.blockStatus.blockLimit) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    TrialDesc trial;
    trial.preStimMS = [task.defaults integerForKey:kDRFPreStimMaxMSKey];
    trial.fixateMS = ([task.defaults integerForKey:kDRFMapStimDurationMSKey] +
                    [task.defaults integerForKey:kDRFMapInterstimDurMSKey]) *
                    [task.defaults integerForKey:kDRFMapStimPerTrialKey];
    trial.driftDirDeg = 0.0;    // default direction
    task.trial = trial;         // transfer the values to task.trial
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)task.pBS];
    MappingBlockStatus mbs = task.mapStimTable.blockStatus;
    [task.dataDoc putEvent:@"mappingBlockStatus" withData:(void *)&mbs];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"DRFIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"DRFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"DRFStarttrial"];
    }
    return nil;
}

@end
