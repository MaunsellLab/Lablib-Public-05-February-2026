//
// GRFEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//
#import "GRFEndtrialState.h"
#import "GRF.h"
#import "GRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4

@interface GRFEndtrialState()

@property (assign) LLReward reward;

@end

@implementation GRFEndtrialState

- (void)stateAction {

    EOTType eotCode;

    [task.stimuli stopAllStimuli];
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    else if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
        eotCode = kEOTCorrect;
    }
    else {
        eotCode = task.behaveMonitor.eotCode;
    }
    
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = 0;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    switch (eotCode) {
    case kEOTFailed:
        if (!task.trial.catchTrial) {
            [task playSoundNamed:@"wrong"];
        }
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kGRFMissTimeoutMSKey]];
        break;
    case kEOTCorrect:
        if (task.trial.instructTrial) {
            blockStatus.instructDone++;
            if ([task.defaults boolForKey:kGRFHideTaskGaborKey]) {
                [self tallyMapStim];
                mappingBlockStatus =  [task.mapStimTable0 mappingBlockStatus];
                [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
            }
        }
        // update if it is not a catch trial or if GRFIncludeCatchTrialsinDoneList is set to YES
        else if ((!task.trial.catchTrial) || ([task.defaults boolForKey:kGRFIncludeCatchTrialsinDoneListKey])) {
            blockStatus.validRepsDone[task.trial.orientationChangeIndex]++;
            [self tallyMapStim];
            mappingBlockStatus =  [task.mapStimTable0 mappingBlockStatus];
            [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
        }
        break;
    case kEOTBroke:
    case kEOTWrong:
    default:
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kGRFErrorTimeoutMSKey]];
        [task playSoundNamed:@"wrong"];
        break;
    }
    EOTType adjustedCode = (task.trial.catchTrial && eotCode == kEOTFailed) ? kEOTCorrect : eotCode;
    [task.behaveMonitor doRewardForEOT:adjustedCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    if (resetFlag) {
        [GRFUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"GRFEndtrial";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GRFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"GRFIntertrial"];
    }
    else {
        return nil;
    }
}

- (void)tallyMapStim;
{
    long numStim = task.stimuli.numMap0Completed;
    [task.mapStimTable0 tallyStimList:nil count:numStim];
    [task.dataDoc putEvent:@"numMap0Stim" withData:&numStim];
    numStim = task.stimuli.numMap1Completed;
    [task.mapStimTable1 tallyStimList:nil count:task.stimuli.numMap1Completed];
    [task.dataDoc putEvent:@"numMap1Stim" withData:&numStim];
}

@end

