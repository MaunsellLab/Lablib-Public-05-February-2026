//
// IDMIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMIntertrialState.h"
#import "IDMUtilities.h"
#import "IDMLocBias.h"
#import <Lablib/LLSystemUtil.h>

enum {kUniform = 0, kExponential};

@interface IDMIntertrialState()

@property long argRand;

@end

@implementation IDMIntertrialState

- (BOOL)checkReps;
{
    // Check that we have at least one rep per block requested.
    BlockStatus *pBS = IDMTask.pBS;
    long numTrials = 0;
    for (long dIndex = 0; dIndex < kNumDirTypes; dIndex++) {
        for (long cIndex = 0; cIndex < kNumChangeTypes; cIndex++) {
            numTrials += pBS->repsPerBlock[dIndex][cIndex];
        }
    }
    if (numTrials < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"IDMIntertrialState"
                informativeText:@"You have specified zero repetitions. Please fix this in the Stimulus dialog."];
        return NO;
    }
    
    // If we've completed the current dir/coh combination, advance to the next
    while (pBS->repsDoneThisBlock[pBS->driftDirType][pBS->changeType] >=
                            pBS->repsPerBlock[pBS->driftDirType][pBS->changeType]) {
        pBS->instructDone = 0;                                      // we'll need new instruction trials
        pBS->changeType = ++pBS->changeType % kNumChangeTypes;      // advance to next change type
        if (++pBS->changesDone >= kNumChangeTypes) {
            pBS->changesDone = 0;
            pBS->driftDirType = ++pBS->driftDirType % kNumDirTypes; // advance to next drift direction
            if (++pBS->driftDirsDone >= kNumDirTypes) {             // completed an entire block?
                [IDMUtilities resetBlockCounters];                  // reset counters for new block
                if (++pBS->blocksDone >= pBS->blockLimit) {         // completed all blocks?
                    return NO;
                }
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
    expireTime = [LLSystemUtil timeFromNow:IDMTask.behaveMonitor.intertrialMS];
    if (![self selectTrial]) {
        IDMTask.mode = kTaskIdle;
        return;
    }
    [IDMTask.dataController startDevices];
}

- (NSString *)name;
{
    return @"IDMIntertrial";
}

- (LLState *)nextState;
{
    if (IDMTask.mode == kTaskIdle) {
        return [IDMTask.stateSystem stateNamed:@"IDMIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDMTask.stateSystem stateNamed:@"IDMStarttrial"];
    }
    return nil;
}

// Select which trial type to do next
- (BOOL)selectTrial;
{
    [IDMUtilities updateBlockStatus];
    if (![self checkReps]) {
        return NO;
    }
    long dType = IDMTask.pBS->driftDirType;
    long cType = IDMTask.pBS->changeType;
    TrialDesc trial;
    trial.changeSide = [IDMTask.locBias biasCorrectedRandomSide];
    trial.driftDirIndex = IDMTask.pBS->driftDirType;
    trial.frozenDots = [IDMTask.defaults boolForKey:kIDMFrozenDotsKey];
    trial.driftDirDeg = ([IDMTask.defaults integerForKey:kIDMPrefDirDegKey] +
                                                            ((IDMTask.pBS->driftDirType == kPrefDir) ? 0 : 180)) % 360;
    trial.changeIndex = cType;
    trial.baseValue = IDMTask.pBS->baseValues[cType];
    trial.instructTrial = IDMTask.pBS->instructDone < IDMTask.pBS->numInstructTrials;
    if (trial.instructTrial) {
        trial.stepIndex = -1;
        trial.stepValue = (cType == kDecChange) ? 0 : 90;
    }
    else {
        long repSum, sIndex;
        long index = rand() % MAX(1, IDMTask.pBS->repsPerBlock[dType][cType] -
                                        IDMTask.pBS->repsDoneThisBlock[dType][cType]) + 1;
        for (sIndex = repSum = 0; sIndex < IDMTask.pBS->numSteps[cType]; sIndex++) {
            if ((repSum += IDMTask.pBS->repsRemainingInBlock[dType][cType][sIndex]) >= index) {
                break;
            }
        }
        trial.frozenDots = [IDMTask.defaults boolForKey:kIDMFrozenDotsKey];
        trial.stepIndex = sIndex;
        trial.stepValue = IDMTask.pBS->stepValue[cType][sIndex];
    }
    trial.preStepMS = [IDMTask.defaults integerForKey:kIDMPreStepMSKey];
    trial.stepMS = [IDMTask.defaults integerForKey:kIDMStepMSKey];
    trial.targetDelayMS = MAX([IDMTask.defaults integerForKey:kIDMTargetDelayMSKey], -trial.stepMS);
    long targetJitterPC = [IDMTask.defaults integerForKey:kIDMTargetJitterPCKey];
    if (targetJitterPC != 0) {
        trial.targetDelayMS += trial.targetDelayMS * ((rand() % (2 * targetJitterPC)) - targetJitterPC) / 100.0;
    }
    IDMTask.trial = trial;         // transfer the values to IDMTask.trial
    return YES;
}
@end
