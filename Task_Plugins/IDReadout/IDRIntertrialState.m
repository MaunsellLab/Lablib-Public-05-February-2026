//
// IDRIntertrialState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRIntertrialState.h"
#import "IDRUtilities.h"
#import "IDRLocBias.h"
#import <Lablib/LLSystemUtil.h>

enum {kUniform = 0, kExponential};

@interface IDRIntertrialState()

@property long argRand;

@end

@implementation IDRIntertrialState

// Check that we have at least one rep per block requested.
- (BOOL)checkReps;
{
    BlockStatus *pBS = IDRTask.pBS;
    long numTrials = 0;
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        numTrials += pBS->repsPerBlock[cIndex];
    }
    if (numTrials < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"IDRIntertrialState"
                informativeText:@"You have specified zero repetitions. Please fix this in the Stimulus dialog."];
        return NO;
    }
    
    // If we've completed the current coherence change, advance to the next
    while (pBS->repsDoneThisBlock[pBS->changeType] >= pBS->repsPerBlock[pBS->changeType]) {
        pBS->instructDone = 0;                                  // we'll need new instruction trials
        pBS->changeType = ++pBS->changeType % kNumChangeTypes;  // advance to next change type
        if (++pBS->changesDone >= kNumChangeTypes) {
            [IDRUtilities resetBlockCounters];                  // reset counters for new block
            if (++pBS->blocksDone >= pBS->blockLimit) {         // completed all blocks?
                return NO;
            }
        }
    }
    return YES;
}

- (id)init;
{
    if ((self = [super init]) != nil) {
        _argRand = -1 * abs(rand());
    }
    return self;
}

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:IDRTask.behaveMonitor.intertrialMS];
    if (![self selectTrial]) {
        IDRTask.mode = kTaskIdle;
        return;
    }
    [IDRTask.dataController startDevices];
}

- (NSString *)name;
{
    return @"IDRIntertrial";
}

- (LLState *)nextState;
{
    if (IDRTask.mode == kTaskIdle) {
        return [IDRTask.stateSystem stateNamed:@"IDRIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDRTask.stateSystem stateNamed:@"IDRStarttrial"];
    }
    return nil;
}

// Select which trial type to do next
- (BOOL)selectTrial;
{
    if ([IDRUtilities updateBlockStatus]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"IDReadout parameter error:" informativeText:
         @"Sum of steps and coherence noise exceeds dot coherence range."];
        return NO;
    }
    if (![self checkReps]) {
        return NO;
    }
    long cType = IDRTask.pBS->changeType;
    TrialDesc trial;
    trial.changeSide = [IDRTask.locBias biasCorrectedRandomSide];
    trial.changeIndex = cType;
    trial.baseCohPC = IDRTask.pBS->baseCohs[cType];
    trial.instructTrial = IDRTask.pBS->instructDone < IDRTask.pBS->numInstructTrials;
    if (trial.instructTrial) {
        trial.stepIndex = -1;
        trial.stepCohPC = (cType == kDecChange) ? 0 : 90;
        trial.cohNoise = NO;
        trial.prefCohNoisePC = trial.probeCohNoisePC = trial.cohNoiseFrameMS = 0;
    }
    else {
        long index = rand() % MAX(1, IDRTask.pBS->repsPerBlock[cType] - IDRTask.pBS->repsDoneThisBlock[cType]) + 1;
        long repSum, sIndex;
        for (sIndex = repSum = 0; sIndex < IDRTask.pBS->numSteps[cType]; sIndex++) {
            if ((repSum += IDRTask.pBS->repsRemainingInBlock[cType][sIndex]) >= index) {
                break;
            }
        }
        trial.stepIndex = sIndex;
        trial.stepCohPC = IDRTask.pBS->stepCohPC[cType][sIndex];
        trial.cohNoise = IDRTask.pBS->cohNoise[cType][sIndex];
        trial.prefCohNoisePC = (trial.cohNoise) ? [IDRTask.defaults floatForKey:kIDRPrefCohNoisePCKey] : 0.0;
        trial.probeCohNoisePC = (trial.cohNoise) ? [IDRTask.defaults floatForKey:kIDRProbeCohNoisePCKey] : 0.0;
        trial.cohNoiseFrameMS = (trial.cohNoise) ? [IDRTask.stimuli roundedNoiseFrameMS] : 0;
    }
    trial.preStepMS = [IDRTask.defaults integerForKey:kIDRPreStepMSKey];
    trial.stepMS = [IDRTask.defaults integerForKey:kIDRStepMSKey];
    trial.targetDelayMS = MAX([IDRTask.defaults integerForKey:kIDRTargetDelayMSKey], -trial.stepMS);
    long targetJitterPC = [IDRTask.defaults integerForKey:kIDRTargetJitterPCKey];
    if (targetJitterPC != 0) {
        trial.targetDelayMS += trial.targetDelayMS * ((rand() % (2 * targetJitterPC)) - targetJitterPC) / 100.0;
    }
    IDRTask.trial = trial;         // transfer the values to IDRTask.trial
    return YES;
}
@end
