//
// PRFEndtrialState.m
// PlaidRFMap
//
// Copyright 2006-2025. All rights reserved.
//
#import "PRFEndtrialState.h"
#import "PRFUtilities.h"

#define kMinTrials      4

@implementation PRFEndtrialState

- (void)stateAction;
{
    long trialCertify;
    BlockStatus status;

    [task.stimuli stopAllStimuli];

// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

    trialCertify = 0;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    
    // Codes have to be sent before juice control because they use the same device.
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    if (eotCode == kEOTCorrect) {
        status = task.blockStatus;
        if (task.blockStatus.leaderStimRemaining == 0) {
            status.contrastsDone[trial.contrast0Index][trial.contrast1Index]++;
            status.nextStimIndex = (status.nextStimIndex + 1) % (status.contrasts * status.contrasts);
            status.stimRemainingThisBlock--;
        }
        else {
            status.leaderStimRemaining--;
        }
        task.blockStatus = status;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.synthDataDevice setSpikeRateHz:kSpontSynthRate atTime:[LLSystemUtil getTimeS]];
    if (task.resetFlag) {
        [PRFUtilities reset];
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"PRFIdle";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"PRFIdle"];
    }
    return [task.stateSystem stateNamed:@"PRFIntertrial"];
}

@end
