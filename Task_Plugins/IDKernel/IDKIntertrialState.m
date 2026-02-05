//
// IDKIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKIntertrialState.h"
#import "IDKUtilities.h"
#import "IDKLocBias.h"
#import <Lablib/LLSystemUtil.h>

enum {kUniform = 0, kExponential};

@interface IDKIntertrialState()

@property long argRand;

@end

@implementation IDKIntertrialState

// Check that we have at least one rep per block requested.
- (BOOL)checkReps;
{
    BlockStatus *pBS = IDKTask.pBS;
    long numTrials = 0;
    for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
        numTrials += pBS->repsPerBlock[cIndex];
    }
    if (numTrials < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"IDKIntertrialState"
                informativeText:@"You have specified zero repetitions. Please fix this in the Stimulus dialog."];
        return NO;
    }
    
    // If we've completed the current coherence change, advance to the next
    while (pBS->repsDoneThisBlock[pBS->changeType] >= pBS->repsPerBlock[pBS->changeType]) {
        pBS->instructDone = 0;                                  // we'll need new instruction trials
        pBS->changeType = ++pBS->changeType % kNumChangeTypes;  // advance to next change type
        if (++pBS->changesDone >= kNumChangeTypes) {
            [IDKUtilities resetBlockCounters];                  // reset counters for new block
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
    expireTime = [LLSystemUtil timeFromNow:IDKTask.behaveMonitor.intertrialMS];
    if (![self selectTrial]) {
        IDKTask.mode = kTaskIdle;
        return;
    }
    [IDKTask.dataController startDevices];
}

- (NSString *)name;
{
    return @"IDKIntertrial";
}

- (LLState *)nextState;
{
    if (IDKTask.mode == kTaskIdle) {
        return [IDKTask.stateSystem stateNamed:@"IDKIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDKTask.stateSystem stateNamed:@"IDKStarttrial"];
    }
    return nil;
}

// Select which trial type to do next
- (BOOL)selectTrial;
{
    if ([IDKUtilities updateBlockStatus]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"IDKernel parameter error:" informativeText:
         @"Sum of steps and coherence noise exceeds dot coherence range."];
        return NO;
    }
    if (![self checkReps]) {
        return NO;
    }
    long cType = IDKTask.pBS->changeType;
    TrialDesc trial;
    trial.changeSide = [IDKTask.locBias biasCorrectedRandomSide];
    trial.changeIndex = cType;
    trial.baseCohPC = IDKTask.pBS->baseCohs[cType];
    trial.instructTrial = IDKTask.pBS->instructDone < IDKTask.pBS->numInstructTrials;
    if (trial.instructTrial) {
        trial.stepIndex = -1;
        trial.stepCohPC = (cType == kDecChange) ? 0 : 90;
        trial.cohNoise = NO;
        trial.cohNoisePC = trial.cohNoiseFrameMS = 0;
    }
    else {
        long index = rand() % MAX(1, IDKTask.pBS->repsPerBlock[cType] - IDKTask.pBS->repsDoneThisBlock[cType]) + 1;
        long repSum, sIndex;
        for (sIndex = repSum = 0; sIndex < IDKTask.pBS->numSteps[cType]; sIndex++) {
            if ((repSum += IDKTask.pBS->repsRemainingInBlock[cType][sIndex]) >= index) {
                break;
            }
        }
        trial.stepIndex = sIndex;
        trial.stepCohPC = IDKTask.pBS->stepCohPC[cType][sIndex];
        trial.cohNoise = IDKTask.pBS->cohNoise[cType][sIndex];
        trial.cohNoisePC = (trial.cohNoise) ? [IDKTask.defaults floatForKey:kIDKCohNoisePCKey] : 0.0;
        trial.cohNoiseFrameMS = (trial.cohNoise) ? [IDKTask.defaults floatForKey:kIDKCohNoiseFrameMSKey] : 0;
    }
    trial.preStepMS = [IDKTask.defaults integerForKey:kIDKPreStepMSKey];
    trial.stepMS = [IDKTask.defaults integerForKey:kIDKStepMSKey];
    trial.targetDelayMS = MAX([IDKTask.defaults integerForKey:kIDKTargetDelayMSKey], -trial.stepMS);
    long targetJitterPC = [IDKTask.defaults integerForKey:kIDKTargetJitterPCKey];
    if (targetJitterPC != 0) {
        trial.targetDelayMS += trial.targetDelayMS * ((rand() % (2 * targetJitterPC)) - targetJitterPC) / 100.0;
    }
    IDKTask.trial = trial;         // transfer the values to IDKTask.trial
    return YES;
}
@end
