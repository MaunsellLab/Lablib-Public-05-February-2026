//
// MTSIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSIntertrialState.h"
#import "MTSUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTSIntertrialState
{
    long argRand;
}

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
    [MTSUtilities updateBlockStatus];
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
    return @"MTSIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTSIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MTSStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next
- (BOOL)selectTrial;
{
    float targetOnsetS, lambda;

    if (task.pBS->blocksDone >= task.pBS->blockLimit) {             // all done, return now
        return NO;
    }
    // Determine target onset time and whether this will be a catch trial
    // Pick a stimulus count for the target, using an exponential distribution
    float catchTrialPC = [task.defaults floatForKey:kMTSCatchTrialPCKey];
    long stimulusMS = [task.defaults integerForKey:kMTSStimDurationMSKey];
    long interstimMS = [task.defaults integerForKey:kMTSInterstimMSKey];
    float meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    long minTargetMS = [task.defaults integerForKey:kMTSPreStimMinMSKey];
    long maxTargetMS = [task.defaults integerForKey:kMTSPreStimMaxMSKey];
    float meanTargetS = [task.defaults integerForKey:kMTSMeanTargetMSKey] / 1000.0;
    float minTargetS = minTargetMS / 1000.0;
    float maxTargetS = maxTargetMS / 1000.0;

    // Decide where to direct attention, and whether the trial will be valid or invalid
    TrialDesc trial = task.trial;
    trial.instructTrial = (task.pBS->instructDone < task.pBS->instructTrials);
    trial.catchTrial = NO;

    // Uniform or exponential distribution of target times
    switch ([task.defaults integerForKey:kMTSStimDistributionKey]) {
    case kExponential:
/*
    To minimize the lower occurence of the first target caused by roundoff,
    the exponential pdf is advanced by half the stimulus period (i.e., stimulus duration + interstimulus interval).
    To make the mean target onset time closer to what is specified by the user, the lambda of the exponential
    is scaled by (mean target onset - minimum target onset + half the stimulus period).
*/
        lambda = (log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz));  // lambda of exp distribution
        for (;;) {
            do {
                float u = [MTSUtilities randUnitInterval:&argRand];         // Press et al. (1992)
                targetOnsetS = -1.0 * log(1.0 - u) / lambda + (minTargetS - 0.5 / meanRateHz);
                                                        // inverse cdf of the exponential target onset distribution
            } while ((targetOnsetS > (maxTargetS + 0.5 / meanRateHz)) && trial.instructTrial);
            if (targetOnsetS > (maxTargetS + 0.5 / meanRateHz)) {
                if ((rand() % 100) < catchTrialPC) {
                    trial.catchTrial = YES;
                    break;
                }
            }
            else {
                long targetIndex = round(targetOnsetS * meanRateHz);
                trial.targetIndex = MAX(targetIndex, 1);                // never let the first stimulus be the target
                trial.numTaskStim = trial.targetIndex + task.behaveMonitor.reactMS / 1000.0 * meanRateHz + 1;
                break;
            }
        }
        break;
    default:
    case kUniform:
        if (!trial.instructTrial && (rand() % 1000) < (catchTrialPC * 10.0)) {
            trial.catchTrial = YES;
        }
        else {
            long targetIndex = round(((minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1))) / 1000.0) * meanRateHz);
            trial.targetIndex = MAX(targetIndex, 1);            // first stimulus is never a target
            trial.numTaskStim = trial.targetIndex + task.behaveMonitor.reactMS / 1000.0 * meanRateHz + 1;
        }
        break;
    }
    if (trial.catchTrial) {
        trial.targetIndex = -1;
        trial.numTaskStim = round(maxTargetMS / 1000.0 * meanRateHz);
        trial.targetOnTimeMS = maxTargetMS;
    }
    else {
        trial.targetOnTimeMS = trial.targetIndex / meanRateHz * 1000.0;
    }
    if ([task.defaults boolForKey:kMTSNoStaircaseKey]) {
        trial.directionChangeDeg = [task.defaults floatForKey:kMTSDirChangeDegKey];
    }
    else {
        trial.directionChangeDeg = task.q->thresholdEstimate[kQuestCondition];
        trial.directionChangeDeg = MIN(trial.directionChangeDeg, [task.defaults floatForKey:kMTSMaxDirChangeDegKey]);
        trial.directionChangeDeg = MAX(trial.directionChangeDeg, [task.defaults floatForKey:kMTSMinDirChangeDegKey]);
   }
    task.trial = trial;
    return YES;
}

@end
