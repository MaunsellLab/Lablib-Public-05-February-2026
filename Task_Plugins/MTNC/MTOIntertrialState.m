//
// MTOIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOIntertrialState.h"
#import "MTOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTOIntertrialState

- (void)dumpTrial;
{
    NSLog(@"catch numTaskStim targetIndex");
    NSLog(@"%5d %11ld %11ld\n", task.trial.catchTrial, task.trial.numTaskStim, task.trial.targetIndex);
}

- (id)init;
{
    if ((self = [super init]) != nil) {
        argRand = -1 * abs(rand());
    }
    return self;
}

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.intertrialMS];
    [MTOUtilities updateBlockStatus];
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)task.pBS];
    [task.stimuli makeStimLists];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"MTOIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTOIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MTOStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next

- (BOOL)selectTrial;
{
    float targetOnsetS, lambdaS;

    if (task.pBS->blocksDone >= task.pBS->blockLimit) {             // all done, return now
        return NO;
    }
    // Determine target onset time and whether this will be a catch trial
    // Pick a stimulus count for the target, using an exponential distribution
    float catchTrialPC = [task.defaults floatForKey:kMTOCatchTrialPCKey];
    long stimulusMS = [task.defaults integerForKey:kMTOStimDurationMSKey];
    long interstimMS = [task.defaults integerForKey:kMTOInterstimMSKey];
    float meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    long minTargetMS = [task.defaults integerForKey:kMTOPreStimMinMSKey];
    long maxTargetMS = [task.defaults integerForKey:kMTOPreStimMaxMSKey];
    float minTargetS = minTargetMS / 1000.0;
    float maxTargetS = maxTargetMS / 1000.0;

    // Decide where to direct attention, and whether the trial will be valid or invalid
    TrialDesc trial = task.trial;
    trial.attendLoc = trial.targetLoc = kTaskGabor;                     // legacy fields, for convenience
    trial.instructTrial = (task.pBS->instructDone < task.pBS->instructTrials);
    trial.targetLoc = kTaskGabor;
    trial.catchTrial = !trial.instructTrial && ((rand() % 100) < catchTrialPC);
    if (trial.catchTrial) {
        trial.targetIndex = -1;
        trial.numTaskStim = round(maxTargetMS / 1000.0 * meanRateHz);
        trial.targetOnTimeMS = maxTargetMS;
    }
    else {
        switch ([task.defaults integerForKey:kMTOStimDistributionKey]) {
            default:
            case kUniform:
                targetOnsetS = (minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1))) / 1000.0;
                break;
           case kExponential:
                lambdaS = 1000.0 / [task.defaults floatForKey:kMTOTargetTauMSKey];
                do {
                    float u = [MTOUtilities randUnitInterval:&argRand]; // random value in rnage [0-1]
                    targetOnsetS = -log(1.0 - u) / lambdaS + (minTargetS - 0.5 / meanRateHz);
                } while (targetOnsetS > (maxTargetS + 0.5 / meanRateHz));
                break;
        }
        trial.targetIndex = MAX(round(targetOnsetS * meanRateHz), 1);   // first stimulus is never a target
        trial.numTaskStim = trial.targetIndex + task.behaveMonitor.reactMS / 1000.0 * meanRateHz + 1;
        trial.targetOnTimeMS = trial.targetIndex / meanRateHz * 1000.0;
    }
    if ([task.defaults boolForKey:kMTONoStaircaseKey]) {
        trial.directionChangeDeg = [task.defaults floatForKey:kMTODirChangeDegKey];
    }
    else {
        trial.directionChangeDeg = task.q->thresholdEstimate[kQuestCondition];
        trial.directionChangeDeg = MIN(trial.directionChangeDeg, [task.defaults floatForKey:kMTOMaxDirChangeDegKey]);
        trial.directionChangeDeg = MAX(trial.directionChangeDeg, [task.defaults floatForKey:kMTOMinDirChangeDegKey]);
   }
    task.trial = trial;
    return YES;
}

@end
