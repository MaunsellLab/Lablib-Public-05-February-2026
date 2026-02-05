//
// IDREndtrialState.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDREndtrialState.h"
#import "IDR.h"
#import "IDRUtilities.h"
#import "IDRLocBias.h"
#import <Lablib/LLSystemUtil.h>

@interface IDREndtrialState()

@end

@implementation IDREndtrialState

- (void)stateAction;
{
    long reactTimeMS;
    EOTType eotCode;
    ExtendedEOTType extendedEOTCode;
    ExtendedEOTType extendedEOTMapping[kEOTTypes] = {0, 1, 7, 4, 5, 6};    // map EOTCodes to extendedEOTCodes

    [IDRTask.stimuli stopAllStimuli];
    expireTime = [LLSystemUtil timeFromNow:0];                  // no delay, except for breaks (below)
    if (IDRTask.mode == kTaskIdle) {                               // flag quits
        eotCode = kEOTQuit;
        extendedEOTCode = kMyEOTQuit;
    }
    else {
        eotCode = IDRTask.behaveMonitor.eotCode;
        extendedEOTCode = extendedEOTMapping[eotCode];
        // kEOTCorrect from the behaveMonitor means only that the eye left the fixation window after the targets
        // appeared and before the reaction time limit. kEOTWrong means that a response was early.
        // In either case, we want to work out whether the response was to a response window.
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            long windowIndex = IDRTask.trial.changeSide;
            BOOL inRespWindow = [IDRTask.behaveMonitor inAnyWindow:IDRTask.respWindows firstWindowIndex:&windowIndex];
            if (!inRespWindow) {
                eotCode = kEOTBroke;            // no response window, just broke (either early or in RT window)
                extendedEOTCode = kMyEOTBroke;
            }
            else if (eotCode == kEOTWrong) {    // broke early, but went to a window
                eotCode = kEOTBroke;
                extendedEOTCode = (windowIndex == IDRTask.trial.changeSide) ? kMyEOTEarlyCorrect : kMyEOTEarlyWrong;
                [IDRTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
            }
            else {                              // responded to window during reaction time
                if (eotCode == kEOTCorrect && windowIndex != IDRTask.trial.changeSide) {
                    eotCode = kEOTWrong;        // responded to wrong window during RT window
                    extendedEOTCode = kMyEOTWrong;
                }
                [IDRTask.locBias processEOT:eotCode sideIndex:IDRTask.trial.changeSide];
                [IDRTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
                [IDRTask.stimuli displayTarget];   // display correct target when correct or wrong (but not early)
            }
            reactTimeMS = IDRTask.behaveMonitor.reactTimeMS;
            [IDRTask.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];
        }
    }
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
//    long trialCertify = ([IDRTask.stimuli monitor].success) ? 0 : (0x1 << kCertifyVideoBit);
    long trialCertify = 0;
    switch (extendedEOTCode) {
        case kMyEOTCorrect:
            if (IDRTask.trial.instructTrial) {                     // count instruct trials regardless of trialCertify
                IDRTask.pBS->instructDone++;
            }
            else if (trialCertify == 0) {                       // correct is a hit
                IDRTask.pBS->repsRemainingInBlock[IDRTask.trial.changeIndex][IDRTask.trial.stepIndex]--;
                IDRTask.pBS->repsDoneThisBlock[IDRTask.pBS->changeType]++;
            }
            break;
        case kMyEOTWrong:
            if (trialCertify == 0 && !IDRTask.trial.instructTrial) {   // wrong is a miss
                IDRTask.pBS->repsRemainingInBlock[IDRTask.trial.changeIndex][IDRTask.trial.stepIndex]--;
                IDRTask.pBS->repsDoneThisBlock[IDRTask.pBS->changeType]++;
            }
            expireTime = [LLSystemUtil timeFromNow:[IDRTask.defaults integerForKey:kIDRWrongPunishMSKey]];
            [IDRTask playSoundNamed:@"wrong"];
            break;
        case kMyEOTIgnored:                                      // no response or no response during RT window
            expireTime = [LLSystemUtil timeFromNow:[IDRTask.defaults integerForKey:kIDRMissTimeoutMSKey]];
            [IDRTask playSoundNamed:@"broke"];
            break;
        case kMyEOTEarlyCorrect:
        case kMyEOTEarlyWrong:
        case kMyEOTBroke:
        case kMyEOTFailed:
            expireTime = [LLSystemUtil timeFromNow:[IDRTask.defaults integerForKey:kIDRErrorTimeoutMSKey]];
            // Fall through
        default:
            [IDRTask playSoundNamed:@"broke"];
            break;
    }
    long rewardAdjustPC = [IDRTask.defaults integerForKey:kIDRRewardAdjustPCKey];
    float adjustFactor = 1.0 + ((IDRTask.trial.changeIndex == kDecChange) ? 1 : -1) * rewardAdjustPC / 100.0;
    
    [IDRTask.behaveMonitor doRewardForEOT:eotCode multiplier:adjustFactor];
    [IDRTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [IDRTask.dataDoc putEvent:@"extendedEOT" withData:(void *)&extendedEOTCode];
    [IDRTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, eotCode};
    [IDRTask.digitalOut outputEventNames:names withData:data];
    if (IDRTask.resetFlag) {
        [IDRUtilities reset];
        IDRTask.resetFlag = NO;
    }
    if (IDRTask.mode == kTaskStopping || IDRTask.mode == kTaskEnding) {     // Requested to stop or quit?
        IDRTask.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"IDREndtrial";
}

- (LLState *)nextState;
{
    if (IDRTask.stimuli.targetView || !IDRTask.behaveMonitor.rewardDone) {
        return nil;
    }
    if (IDRTask.mode == kTaskIdle) {
        return [IDRTask.stateSystem stateNamed:@"IDRIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDRTask.stateSystem stateNamed:@"IDRIntertrial"];
    }
    else {
        return nil;
    }
}

@end
