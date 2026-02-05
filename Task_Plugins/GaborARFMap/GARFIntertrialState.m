//
// GARFIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFIntertrialState.h"
#import "GARFUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation GARFIntertrialState

- (void)dumpTrial;
{
    NSLog(@"\n catch  numTaskStim targetIndex");
    NSLog(@"%d %ld %ld\n", task.trial.catchTrial, task.trial.numTaskStim, task.trial.targetIndex);
}

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.intertrialMS];
    [GARFUtilities updateBlockStatus];
    if (![self selectTrial] || mappingBlockStatus.blocksDone >= mappingBlockStatus.blockLimit) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.stimuli makeStimLists];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"GARFIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GARFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"GARFStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next

- (BOOL)selectTrial;
{
    long targetIndex, maxTargetIndex;
    long index, repsDone, repsNeeded;
    long stimulusMS, interstimMS, reactMS;
    long minTargetMS, maxTargetMS;
    float minTargetS, maxTargetS, meanTargetS, meanRateHz, lambda;
    float u, targetOnsetS;
    float catchTrialPC, catchTrialMaxPC;
    extern long argRand;
    BlockStatus *pBS = &blockStatus;
    TrialDesc trial = task.trial;

    // First check that the user hasn't changed any of the entries affecting block size

    for (index = repsDone = repsNeeded = 0; index < pBS->changes; index++) {
        repsNeeded += pBS->validReps[index] + pBS->invalidReps[index];
        repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
    }
    if (repsDone >= repsNeeded) {
        for (index = 0; index < pBS->changes; index++) {
            pBS->validRepsDone[index] = pBS->invalidRepsDone[index] = 0;
        }
        pBS->instructDone = 0;
        pBS->blocksDone++;
    }

    // Determine target onset time and whether it is a catch trial

    // Pick a stimulus count for the target, using an exponential distribution
    catchTrialPC = [task.defaults floatForKey:kGARFCatchTrialPCKey];
    catchTrialMaxPC = [task.defaults floatForKey:kGARFCatchTrialMaxPCKey];
    stimulusMS = [task.defaults integerForKey:kGARFStimDurationMSKey];
    interstimMS = [task.defaults integerForKey:kGARFInterstimMSKey];
    minTargetMS = [task.defaults integerForKey:kGARFPreStimMinMSKey];
    maxTargetMS = [task.defaults integerForKey:kGARFPreStimMaxMSKey];
    meanTargetS = [task.defaults integerForKey:kGARFMeanTargetMSKey] / 1000.0;
    minTargetS = minTargetMS / 1000.0;
    maxTargetS = maxTargetMS / 1000.0;
    reactMS = task.behaveMonitor.reactMS; 

// Decide which orientation change to do, and whether it will be valid or invalid

    trial.instructTrial = (pBS->instructDone < pBS->instructTrials);
    for (;;) {
        index = rand() % pBS->changes;
        BOOL valid = (trial.instructTrial) ? YES : rand() % 2;
        if (valid) {
            if (pBS->validRepsDone[index] < pBS->validReps[index]) {
                break;
            }
        }
        else {
            if (pBS->invalidRepsDone[index] < pBS->invalidReps[index]) {
                break;
            }
        }
    }
    trial.orientationChangeIndex = index;

// Uniform or exponential distribution of target times

    meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    maxTargetIndex = maxTargetS * meanRateHz;         // last position for target
    trial.catchTrial = NO;
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:kGARFStimDistributionKey]) {
    case kUniform:
        if (!trial.instructTrial && (rand() % 1000) <= (catchTrialPC * 10.0)) {
            trial.catchTrial = YES;
            targetIndex = maxTargetIndex;
        }
        else {
            targetIndex = round(((minTargetMS + (rand() % (maxTargetMS - minTargetMS +1))) / 1000.0) * meanRateHz);
        }
        break;
    case kExponential:
    default:
/*
    To minimize the lower occurence of the first target caused by roundoff,
    the exponential pdf is advanced by half the stimulus period (i.e., stimulus duration + interstimulus interval).
    To make the mean target onset time closer to what is specified by the user, the lambda of the exponential
    is scaled by (mean target onset - minimum target onset + half the stimulus period).
*/
        lambda = log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz);    // lambda of exponential distribution
        for (;;) {
            do {
                u = [GARFUtilities randUnitInterval:&argRand];  // from Press et al. (1992), use when understood
                targetOnsetS = -1.0 * log(1.0 - u) / lambda + (minTargetS - 0.5 / meanRateHz);
                                                        // inverse cdf of the exponential target onset distribution
            } while ((targetOnsetS > (maxTargetS + 0.5 / meanRateHz)) && trial.instructTrial);
            if (targetOnsetS > (maxTargetS + 0.5 / meanRateHz)) {
                if ((rand() % 1000) < (catchTrialPC / catchTrialMaxPC * 1000.0)) {
                    targetIndex = maxTargetIndex;
                    trial.catchTrial = YES;
                    break;
                }
            }
            else {
                targetIndex = round(targetOnsetS * meanRateHz);
                break;
            }
        }
        break;
    }
    trial.targetIndex = targetIndex;
    trial.orientationChangeDeg = pBS->orientationChangeDeg[trial.orientationChangeIndex];
    trial.numTaskStim = targetIndex + ((trial.catchTrial) ? 0 : reactMS / 1000.0 * meanRateHz + 1);
    task.trial = trial;
    return YES;
}

@end
