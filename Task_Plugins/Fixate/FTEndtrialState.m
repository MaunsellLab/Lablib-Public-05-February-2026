//
// FTEndtrialState.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTEndtrialState.h"
#import "FT.h"
#import <Lablib/LLSystemUtil.h>

@implementation FTEndtrialState

- (void)stateAction;
{
    long trialCertify;
    
    [task.stimuli erase];
    [task.dataDoc putEvent:@"fixOff"];
    
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

    trialCertify = (task.stimuli.monitor.success) ? 0 : (0x1 << kCertifyVideoBit);
    if (eotCode != kEOTQuit) {
        if (task.behaveMonitor.state == kBehaveStateDone) {
            eotCode = task.behaveMonitor.eotCode;
        }
        else if (task.behaveMonitor.state == kBehaveStateReady) {        // finished with animal still fixating
            eotCode = kEOTCorrect;
        }
    }
    switch (eotCode) {
        case kEOTCorrect:
            break;
        case kEOTWrong:
        default:
            [task playSoundNamed:@"wrong"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.synthDataDevice setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
    if (task.mode == kTaskStopping) {                        // Requested to stop
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState;
{
    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"Idle"];
    }
    else {
        return [task.stateSystem stateNamed:@"Intertrial"];
    }
}

@end
