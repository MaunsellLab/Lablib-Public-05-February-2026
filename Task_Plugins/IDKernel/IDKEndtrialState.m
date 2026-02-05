//
// IDKEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKEndtrialState.h"
#import "IDK.h"
#import "IDKUtilities.h"
#import "IDKLocBias.h"
#import <Lablib/LLSystemUtil.h>

@interface IDKEndtrialState()

@end

@implementation IDKEndtrialState

- (void)stateAction;
{
    long reactTimeMS;
    EOTType eotCode;
    ExtendedEOTType extendedEOTCode;
    ExtendedEOTType extendedEOTMapping[kEOTTypes] = {0, 1, 7, 4, 5, 6};    // map EOTCodes to extendedEOTCodes

    [IDKTask.stimuli stopAllStimuli];
    expireTime = [LLSystemUtil timeFromNow:0];                  // no delay, except for breaks (below)
    if (IDKTask.mode == kTaskIdle) {                               // flag quits
        eotCode = kEOTQuit;
        extendedEOTCode = kMyEOTQuit;
    }
    else {
        eotCode = IDKTask.behaveMonitor.eotCode;
        extendedEOTCode = extendedEOTMapping[eotCode];
        // kEOTCorrect from the behaveMonitor means only that the eye left the fixation window after the targets
        // appeared and before the reaction time limit. kEOTWrong means that a response was early.
        // In either case, we want to work out whether the response was to a response window.
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            long windowIndex = IDKTask.trial.changeSide;
            BOOL inRespWindow = [IDKTask.behaveMonitor inAnyWindow:IDKTask.respWindows firstWindowIndex:&windowIndex];
            if (!inRespWindow) {
                eotCode = kEOTBroke;            // no response window, just broke (either early or in RT window)
                extendedEOTCode = kMyEOTBroke;
            }
            else if (eotCode == kEOTWrong) {    // broke early, but went to a window
                eotCode = kEOTBroke;
                extendedEOTCode = (windowIndex == IDKTask.trial.changeSide) ? kMyEOTEarlyCorrect : kMyEOTEarlyWrong;
                [IDKTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
            }
            else {                              // responded to window during reaction time
                if (eotCode == kEOTCorrect && windowIndex != IDKTask.trial.changeSide) {
                    eotCode = kEOTWrong;        // responded to wrong window during RT window
                    extendedEOTCode = kMyEOTWrong;
                }
                [IDKTask.locBias processEOT:eotCode sideIndex:IDKTask.trial.changeSide];
                [IDKTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
                [IDKTask.stimuli displayTarget];   // display correct target when correct or wrong (but not early)
            }
            reactTimeMS = IDKTask.behaveMonitor.reactTimeMS;
            [IDKTask.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];
        }
    }
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = ([IDKTask.stimuli monitor].success) ? 0 : (0x1 << kCertifyVideoBit);
    switch (extendedEOTCode) {
        case kMyEOTCorrect:
            if (IDKTask.trial.instructTrial) {                     // count instruct trials regardless of trialCertify
                IDKTask.pBS->instructDone++;
            }
            else if (trialCertify == 0) {                       // correct is a hit
                IDKTask.pBS->repsRemainingInBlock[IDKTask.trial.changeIndex][IDKTask.trial.stepIndex]--;
                IDKTask.pBS->repsDoneThisBlock[IDKTask.pBS->changeType]++;
            }
            break;
        case kMyEOTWrong:
            if (trialCertify == 0 && !IDKTask.trial.instructTrial) {   // wrong is a miss
                IDKTask.pBS->repsRemainingInBlock[IDKTask.trial.changeIndex][IDKTask.trial.stepIndex]--;
                IDKTask.pBS->repsDoneThisBlock[IDKTask.pBS->changeType]++;
            }
            expireTime = [LLSystemUtil timeFromNow:[IDKTask.defaults integerForKey:kIDKWrongPunishMSKey]];
            [IDKTask playSoundNamed:@"wrong"];
            break;
        case kMyEOTIgnored:                                      // no response or no response during RT window
            expireTime = [LLSystemUtil timeFromNow:[IDKTask.defaults integerForKey:kIDKMissTimeoutMSKey]];
            [IDKTask playSoundNamed:@"broke"];
            break;
        case kMyEOTEarlyCorrect:
        case kMyEOTEarlyWrong:
        case kMyEOTBroke:
        case kMyEOTFailed:
            expireTime = [LLSystemUtil timeFromNow:[IDKTask.defaults integerForKey:kIDKErrorTimeoutMSKey]];
            // Fall through
        default:
            [IDKTask playSoundNamed:@"broke"];
            break;
    }
    long rewardAdjustPC = [IDKTask.defaults integerForKey:kIDKRewardAdjustPCKey];
    float adjustFactor = 1.0 + ((IDKTask.trial.changeIndex == kDecChange) ? 1 : -1) * rewardAdjustPC / 100.0;
    
    [IDKTask.behaveMonitor doRewardForEOT:eotCode multiplier:adjustFactor];
    [IDKTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [IDKTask.dataDoc putEvent:@"extendedEOT" withData:(void *)&extendedEOTCode];
    [IDKTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, eotCode};
    [IDKTask.digitalOut outputEventNames:names withData:data];
    if (IDKTask.resetFlag) {
        [IDKUtilities reset];
        IDKTask.resetFlag = NO;
    }
    if (IDKTask.mode == kTaskStopping || IDKTask.mode == kTaskEnding) {     // Requested to stop or quit?
        IDKTask.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"IDKEndtrial";
}

- (LLState *)nextState;
{
    if (IDKTask.stimuli.targetView || !IDKTask.behaveMonitor.rewardDone) {
        return nil;
    }
    if (IDKTask.mode == kTaskIdle) {
        return [IDKTask.stateSystem stateNamed:@"IDKIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDKTask.stateSystem stateNamed:@"IDKIntertrial"];
    }
    else {
        return nil;
    }
}

@end
