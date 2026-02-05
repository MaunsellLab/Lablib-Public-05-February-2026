//
//  VFEndtrialState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//
//#import "VFMap.h"
#import "VFEndtrialState.h"
#import "VF.h"
#import "VFUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4

@interface VFEndtrialState()
 
@end

@implementation VFEndtrialState

- (void)stateAction
{
    [task.stimuli stopAllStimuli];

// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

    long trialCertify = 0;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    
    // While using a single ITC, these codes have to be sent before juice control because that happens in a separate thread.
    
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    switch (eotCode) {
    case kEOTFailed:
        [task playSoundNamed:@"wrong"];
        break;
    case kEOTCorrect:
        [task.mapStimTable tallyStimList:nil upToFrame:-1];
        mappingBlockStatus = [task.mapStimTable mappingBlockStatus];
        break;
    case kEOTWrong:
    default:
        [task playSoundNamed:@"wrong"];
        break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.synthDataDevice setSpikeRateHz:[VFUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [VFUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"VFIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"VFIntertrial"];
    }
    else {
        return nil;
    }
}

@end
