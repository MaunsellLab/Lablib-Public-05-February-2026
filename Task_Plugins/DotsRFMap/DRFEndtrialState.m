//
// DRFEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//
#import "DRFEndtrialState.h"
#import "DRF.h"
#import "DRFUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4

@interface DRFEndtrialState()

@property (assign) LLReward reward;

@end

@implementation DRFEndtrialState

- (void)stateAction {

    EOTType eotCode;

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    // A correct trial ends without the behavior controller registering a target time, detecting a response, or calling
    // a timeout. Breaks occur before the stimulus starts (and preStimTime is registered).  Ignores are simple.  In
    // other cases, eotCode will be kEOTWrong. Breaks during stim presentations can be detected because the flag
    // task.stimuli.stimActive will be YES.
    else {
        eotCode = task.behaveMonitor.eotCode;
        if (eotCode != kEOTBroke && eotCode != kEOTIgnored) {
            eotCode = (task.stimuli.stimActive) ? kEOTBroke : kEOTCorrect;
        }
    }
    // Now that we've sorted out whether the stimuli were running, we can stop all the stimuli
    [task.stimuli stopAllStimuli];
    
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
        [task playSoundNamed:@"wrong"];
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kDRFMissTimeoutMSKey]];
        break;
    case kEOTCorrect:
        [self tallyMapStim];
        MappingBlockStatus status = task.mapStimTable.blockStatus;
        [task.dataDoc putEvent:@"mappingBlockStatus" withData:&status];
        break;
    case kEOTBroke:
    case kEOTWrong:
    default:
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kDRFErrorTimeoutMSKey]];
        [task playSoundNamed:@"wrong"];
        break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    if (task.resetFlag) {
        [DRFUtilities reset];
        task.resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"DRFEndtrial";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"DRFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"DRFIntertrial"];
    }
    else {
        return nil;
    }
}

- (void)tallyMapStim;
{
    long numStim = task.stimuli.numMapCompleted;
    [task.mapStimTable tallyStimList:nil count:numStim];
    [task.dataDoc putEvent:@"numMapStim" withData:&numStim];
}

@end

