//
//  MTCIntertrialState.m
//  Experiment
//
//  Copyright 2006-2022 All rights reserved.
//

#import "MTCIntertrialState.h"
#import "MTCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation MTCIntertrialState

- (void)dumpTrial;
{
    NSLog(@"\n catch  numStim targetIndex");
    NSLog(@"%d %ld %ld\n", task.trial.catchTrial, task.trial.numStim, task.trial.targetIndex);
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
    [MTCUtilities updateBlockStatus];
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)task.pBS];
    [task.stimuli makeStimList];
    [task.dataController startDevice];
}

- (NSString *)name;
{
    return @"MTCIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTCIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MTCStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next

- (BOOL)selectTrial;
{
    float targetOnsetS, lambda;
    TrialDesc trial = task.trial;

    if (task.pBS->stimPerLocation == 0) {                           // no task trials -- just instruction trials
        if (task.pBS->instructTrials == 0) {                        // (or nothing at all)
            task.pBS->blocksDone = task.pBS->blockLimit;            // flag that we're done
        }
        else if (task.pBS->instructDone >= task.pBS->instructTrials) {   // only instruction trials
            task.pBS->blocksDone++;
            task.pBS->locationsDone = task.pBS->instructDone = 0;
            task.pBS->attendLoc = rand() % kNumLocations;           // just pick a random location for instruct only
        }
    }
    else {                                  // Check whether we've collected a complete set for this attended location
        long minStimDone = [MTCUtilities minStimDone:task.pBS->stimDone[task.pBS->attendLoc]];
        if (minStimDone >= (task.pBS->blocksDone + 1) * task.pBS->stimPerLocation) {
            if (++(task.pBS->locationsDone) >= kNumLocations) {      // finished all locations? Start a new block
                task.pBS->blocksDone++;
                task.pBS->locationsDone = 0;
            }
            do {
                task.pBS->attendLoc = rand() % kNumLocations;
            } while ([MTCUtilities minStimDone:task.pBS->stimDone[task.pBS->attendLoc]] >=
                                                            (task.pBS->blocksDone + 1) * task.pBS->stimPerLocation);
            task.pBS->instructDone = 0;
        }
    }
    if (task.pBS->blocksDone >= task.pBS->blockLimit) {             // all done, return now
        return NO;
    }
    // Determine target onset time and whether this will be a catch trial
    // Pick a stimulus count for the target, using an exponential distribution
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    float catchTrialPC = [defaults floatForKey:kMTCCatchTrialPCKey];
    long stimulusMS = [defaults integerForKey:kMTCStimDurationMSKey];
    long interstimMS = [defaults integerForKey:kMTCInterstimMSKey];
    float meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    long minTargetMS = [defaults integerForKey:kMTCMinPreStimMSKey];
    long maxTargetMS = [defaults integerForKey:kMTCMaxPreStimMSKey];
    float meanTargetS = [defaults integerForKey:kMTCMeanTargetMSKey] / 1000.0;;
    float minTargetS = minTargetMS / 1000.0;
    float maxTargetS = maxTargetMS / 1000.0;

    // Decide where to direct attention, and whether the trial will be valid or invalid
    trial.attendLoc = task.pBS->attendLoc;
    trial.instructTrial = (task.pBS->instructDone < task.pBS->instructTrials);
    trial.catchTrial = (stimulusMS == 0);                       // no stimulus forces a catch trial, init no otherwise

    // Uniform or exponential distribution of target times
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:kMTCStimDistributionKey]) {
        case kUniform:
            if (!trial.instructTrial && (rand() % 1000) < (catchTrialPC * 10.0)) {
                trial.catchTrial = YES;
            }
            else {
                long targetIndex = round(((minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1))) / 1000.0) * meanRateHz);
                trial.targetIndex = MAX(targetIndex, 1);            // first stimulus is never a target
                trial.numStim = trial.targetIndex + task.behaveMonitor.reactMS / 1000.0 * meanRateHz + 1;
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
        lambda = (log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz));  // lambda of exp distribution
        for (;;) {
            do {
                float u = [MTCUtilities randUnitInterval:&argRand];         // Press et al. (1992)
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
                trial.numStim = trial.targetIndex + task.behaveMonitor.reactMS / 1000.0 * meanRateHz + 1;
                break;
            }
        }
        break;
    }
    if (trial.catchTrial) {
        trial.targetIndex = -1;
        trial.numStim = round(maxTargetMS / 1000.0 * meanRateHz);
        trial.targetOnTimeMS = maxTargetMS;
    }
    else {
        trial.targetOnTimeMS = trial.targetIndex / meanRateHz * 1000.0;
    }
    trial.targetLoc = trial.attendLoc;
    if (!trial.instructTrial && !trial.catchTrial && [defaults integerForKey:kMTCInvalidTrialPCKey] >= (rand() % 100)) {
        trial.targetLoc = (trial.attendLoc + 1 + (rand() % (kNumLocations - 1))) % kNumLocations;
        // try scrambling the random number generator to stop clustering of invalids
        for (long index = 0; index < 25; index++) {
           rand();
        }
    }
    if ([defaults boolForKey:kMTCNoStaircaseKey]) {
        NSString *keys[kNumLocations] = {kMTCDirChangeRF0DegKey, kMTCDirChangeRF1DegKey, kMTCDirChangeFarDegKey};
        trial.directionChangeDeg = [defaults floatForKey:keys[trial.targetLoc]];
    }
    else {
        trial.directionChangeDeg = task.q[trial.targetLoc].thresholdEstimate[kQuestCondition];
        trial.directionChangeDeg = MIN(trial.directionChangeDeg, [defaults floatForKey:kMTCMaxDirChangeDegKey]);
        trial.directionChangeDeg = MAX(trial.directionChangeDeg, [defaults floatForKey:kMTCMinDirChangeDegKey]);
   }
    task.trial = trial;
    return YES;
}

@end
