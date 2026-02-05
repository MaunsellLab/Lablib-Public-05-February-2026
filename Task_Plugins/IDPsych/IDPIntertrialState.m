//
// IDPIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPIntertrialState.h"
#import "IDPUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDPIntertrialState

- (void)stateAction;
{
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.intertrialMS];
    if (![self selectTrial]) {
        task.mode = kTaskIdle;
        return;
    }
    [task.stimuli makeStimuli];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"IDPIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"IDPIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"IDPStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next
- (BOOL)selectTrial;
{
    TrialDesc trial;
    
    // First check whether we've hit the step-size limit
    float limitStepPC = [task.defaults floatForKey:kIDPLimitStepPCKey];
    long limitTrials = [task.defaults integerForKey:kIDPLimitTrialsKey];
    StairType sepStairs = [task.defaults integerForKey:kIDPJointStairsKey];
    trial.changeLoc = rand() % kNumLocations;
    trial.stepDir = [task.defaults integerForKey:kIDPCohTaskModeKey];
    switch (trial.stepDir) {
        case kBothTaskMode:
            trial.stepDir = rand() % kTrialTypes;           // convert bidirectional to either inc or dec for this trial
            if (sepStairs == kLRStair) {
                LLStaircase *LRDecStair = [task.staircases objectForKey:@"LRDec"];
                LLStaircase *LRIncStair = [task.staircases objectForKey:@"LRInc"];
                if (LRDecStair.step <= limitStepPC && LRIncStair.step <= limitStepPC &&
                                    LRDecStair.numTrials >= limitTrials && LRIncStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = (trial.stepDir == (StepDir)kDecTaskMode) ? LRDecStair : LRIncStair;
            }
            else {
                LLStaircase *LDecStair = [task.staircases objectForKey:@"LDec"];
                LLStaircase *LIncStair = [task.staircases objectForKey:@"LInc"];
                LLStaircase *RDecStair = [task.staircases objectForKey:@"RDec"];
                LLStaircase *RIncStair = [task.staircases objectForKey:@"RInc"];
                if (LDecStair.step <= limitStepPC && RDecStair.step <= limitStepPC &&
                                LIncStair.step <= limitStepPC && RIncStair.step <= limitStepPC &&
                                LDecStair.numTrials >= limitTrials && RDecStair.numTrials >= limitTrials &&
                                LIncStair.numTrials >= limitTrials && RIncStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = (trial.stepDir == (StepDir)kDecTaskMode) ?
                                ((trial.changeLoc == kDotsLeft) ?  LDecStair : RDecStair) :
                ((trial.changeLoc == kDotsLeft) ?  LIncStair : RIncStair);
           }
            break;
        case kDecTaskMode:
            if (sepStairs == kLRStair) {
                LLStaircase *LRDecStair = [task.staircases objectForKey:@"LRDec"];
                if (LRDecStair.step <= limitStepPC && LRDecStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = LRDecStair;
            }
            else {
                LLStaircase *LDecStair = [task.staircases objectForKey:@"LDec"];
                LLStaircase *RDecStair = [task.staircases objectForKey:@"RDec"];
                if (LDecStair.step <= limitStepPC && RDecStair.step <= limitStepPC &&
                                LDecStair.numTrials >= limitTrials && RDecStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = (trial.changeLoc == kDotsLeft) ? LDecStair : RDecStair;
            }
            break;
        case kIncTaskMode:
            if (sepStairs == kLRStair) {
                LLStaircase *LRIncStair = [task.staircases objectForKey:@"LRInc"];
                if (LRIncStair.step <= limitStepPC && LRIncStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = LRIncStair;
            }
            else {
                LLStaircase *LIncStair = [task.staircases objectForKey:@"LInc"];
                LLStaircase *RIncStair = [task.staircases objectForKey:@"RInc"];
                if (LIncStair.step <= limitStepPC && RIncStair.step <= limitStepPC &&
                                LIncStair.numTrials >= limitTrials && RIncStair.numTrials >= limitTrials) {
                    return NO;
                }
                task.activeStaircase = (trial.changeLoc == kDotsLeft) ? LIncStair : RIncStair;
            }
            break;
    }
    trial.baseCohPC = [task.defaults integerForKey:kIDPBaseCohPCKey];
    task.activeStaircase.baseValue = trial.baseCohPC;
    trial.stepCohPC = task.activeStaircase.value;
    trial.taskMode = [task.defaults integerForKey:kIDPCohTaskModeKey];
    trial.baseDurMS = [task.defaults integerForKey:kIDPBaseDurMSKey];
    trial.stepDurMS = [task.defaults integerForKey:kIDPStepDurMSKey];
    trial.stairType = ([task.defaults integerForKey:kIDPJointStairsKey] == kLRStair) ? kLRStair :
                                        (trial.changeLoc == kDotsLeft) ? kLStair : kRStair;
    trial.threshStepsPC = task.activeStaircase.step;
    task.trial = trial;
    return YES;
}

@end
