//
// RFEndtrialState.m
// RFMap
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFEndtrialState.h"
#import "RFMapUtilityFunctions.h"

@implementation RFEndtrialState

- (void)stateAction;
{
    EOTType eotCode;

    stimuli.behaviorMode = kBehaviorRunning;
    [stimuli setFixSpot:NO];
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    else {
        eotCode = task.behaveMonitor.eotCode;
        if (eotCode == kEOTTypes) {             // no break, no response == correct
            eotCode = kEOTCorrect;
        }
    }

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = 0;
    switch (eotCode) {
    case kEOTCorrect:
        expireTime = [LLSystemUtil timeFromNow:0];              // no delay, except for breaks (below)
        break;
    case kEOTWrong:
    default:
        [task playSoundNamed:@"wrong"];
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kRFMissTimeoutMSKey]];
        break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.synthDataDevice setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        reset();
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name {

    return @"RFEndTrial";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode != kTaskRunning) {
        return [task.stateSystem stateNamed:@"RFIdle"];
    }
    else {
        return [task.stateSystem stateNamed:@"RFIntertrial"];
    }
}

@end
