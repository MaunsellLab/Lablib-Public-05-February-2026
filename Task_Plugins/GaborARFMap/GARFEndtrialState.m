//
// GARFEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//
#import "GARFEndtrialState.h"
#import "GARF.h"
#import "GARFUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4

@interface GARFEndtrialState()

@property (assign) LLReward reward;

@end

@implementation GARFEndtrialState

- (void)stateAction {

    EOTType eotCode;

    [task.stimuli stopAllStimuli];
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    else {
        eotCode = task.behaveMonitor.eotCode;
        if (eotCode != kEOTBroke && eotCode != kEOTIgnored) {
            eotCode = kEOTCorrect;
        }
    }
    
//    if (task.trial.catchTrial && task.stimuli.targetOnFrame >= 0) {
//        eotCode = kEOTCorrect;
//    }
    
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
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kGARFPlaySoundsKey]) {
                [task playSoundNamed:@"wrong"];
            }
        }
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kGARFMissTimeoutMSKey]];
        break;
    case kEOTCorrect:
        if (task.trial.instructTrial) {
            blockStatus.instructDone++;
            if ([task.defaults boolForKey:kGARFHideTaskGaborKey]) {
                [self tallyMapStim];
                mappingBlockStatus =  [task.mapStimTable0 mappingBlockStatus];
                [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
            }
        }
        // update if it is not a catch trial or if GARFIncludeCatchTrialsinDoneList is set to YES
        else if ((!task.trial.catchTrial) || ([task.defaults boolForKey:kGARFIncludeCatchTrialsinDoneListKey])) {
            blockStatus.validRepsDone[task.trial.orientationChangeIndex]++;
            [self tallyMapStim];
            mappingBlockStatus =  [task.mapStimTable0 mappingBlockStatus];
            [task.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
        }
        break;
    case kEOTBroke:
    case kEOTWrong:
    default:
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kGARFErrorTimeoutMSKey]];
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kGARFPlaySoundsKey]) {
                [task playSoundNamed:@"wrong"];
            }
        break;
    }
    EOTType adjustedCode = (task.trial.catchTrial && eotCode == kEOTFailed) ? kEOTCorrect : eotCode;
    [task.behaveMonitor doRewardForEOT:adjustedCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    if (resetFlag) {
        [GARFUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"GARFEndtrial";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"GARFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"GARFIntertrial"];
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

