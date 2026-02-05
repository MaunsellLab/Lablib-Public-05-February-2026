//
// IDMEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMEndtrialState.h"
#import "IDM.h"
#import "IDMUtilities.h"
#import "IDMLocBias.h"
#import <Lablib/LLSystemUtil.h>

@interface IDMEndtrialState()

@end

@implementation IDMEndtrialState

- (void)stateAction;
{
    long reactTimeMS;
    EOTType eotCode;
    ExtendedEOTType extendedEOTCode;
    ExtendedEOTType extendedEOTMapping[kEOTTypes] = {0, 1, 7, 4, 5, 6};    // map EOTCodes to extendedEOTCodes

    [IDMTask.stimuli stopAllStimuli];
    expireTime = [LLSystemUtil timeFromNow:0];                  // no delay, except for breaks (below)
    if (IDMTask.mode == kTaskIdle) {                               // flag quits
        eotCode = kEOTQuit;
        extendedEOTCode = kMyEOTQuit;
    }
    else {
        eotCode = IDMTask.behaveMonitor.eotCode;
        extendedEOTCode = extendedEOTMapping[eotCode];
        // kEOTCorrect from the behaveMonitor means only that the eye left the fixation window after the targets
        // appeared and before the reaction time limit. kEOTWrong means that a response was early.
        // In either case, we want to work out whether the response was to a response window.
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            long windowIndex = IDMTask.trial.changeSide;
            BOOL inRespWindow = [IDMTask.behaveMonitor inAnyWindow:IDMTask.respWindows firstWindowIndex:&windowIndex];
            if (!inRespWindow) {
                eotCode = kEOTBroke;            // no response window, just broke (either early or in RT window)
                extendedEOTCode = kMyEOTBroke;
            }
            else if (eotCode == kEOTWrong) {    // broke early, but went to a window
                eotCode = kEOTBroke;
                extendedEOTCode = (windowIndex == IDMTask.trial.changeSide) ? kMyEOTEarlyCorrect : kMyEOTEarlyWrong;
                [IDMTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
            }
            else {                              // responded to window during reaction time
                if (eotCode == kEOTCorrect && windowIndex != IDMTask.trial.changeSide) {
                    eotCode = kEOTWrong;        // responded to wrong window during RT window
                    extendedEOTCode = kMyEOTWrong;
                }
                [IDMTask.locBias processEOT:eotCode sideIndex:IDMTask.trial.changeSide];
                [IDMTask.dataDoc putEvent:@"targetChosen" withData:(void *)&windowIndex];
                [IDMTask.stimuli displayTarget];   // display correct target when correct or wrong (but not early)
            }
            reactTimeMS = IDMTask.behaveMonitor.reactTimeMS;
            [IDMTask.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];
        }
    }
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = ([IDMTask.stimuli monitor].success) ? 0 : (0x1 << kCertifyVideoBit);
    switch (extendedEOTCode) {
        case kMyEOTCorrect:
            if (IDMTask.trial.instructTrial) {                     // count instruct trials regardless of trialCertify
                IDMTask.pBS->instructDone++;
            }
            else if (trialCertify == 0) {                       // correct is a hit
                IDMTask.pBS->repsRemainingInBlock[IDMTask.trial.driftDirIndex][IDMTask.trial.changeIndex][IDMTask.trial.stepIndex]--;
                IDMTask.pBS->repsDoneThisBlock[IDMTask.pBS->driftDirType][IDMTask.pBS->changeType]++;
            }
            break;
        case kMyEOTWrong:
            if (trialCertify == 0 && !IDMTask.trial.instructTrial) {   // wrong is a miss
                IDMTask.pBS->repsRemainingInBlock[IDMTask.trial.driftDirIndex][IDMTask.trial.changeIndex][IDMTask.trial.stepIndex]--;
                IDMTask.pBS->repsDoneThisBlock[IDMTask.pBS->driftDirType][IDMTask.pBS->changeType]++;
            }
            expireTime = [LLSystemUtil timeFromNow:[IDMTask.defaults integerForKey:kIDMWrongPunishMSKey]];
            [IDMTask playSoundNamed:@"wrong"];
            break;
        case kMyEOTIgnored:                                      // no response or no response during RT window
            expireTime = [LLSystemUtil timeFromNow:[IDMTask.defaults integerForKey:kIDMMissTimeoutMSKey]];
            [IDMTask playSoundNamed:@"broke"];
            break;
        case kMyEOTEarlyCorrect:
        case kMyEOTEarlyWrong:
        case kMyEOTBroke:
        case kMyEOTFailed:
            expireTime = [LLSystemUtil timeFromNow:[IDMTask.defaults integerForKey:kIDMErrorTimeoutMSKey]];
            // Fall through
        default:
            [IDMTask playSoundNamed:@"broke"];
            break;
    }
    long rewardAdjustPC = [IDMTask.defaults integerForKey:kIDMRewardAdjustPCKey];
    float adjustFactor = 1.0 + ((IDMTask.trial.changeIndex == kDecChange) ? 1 : -1) * rewardAdjustPC / 100.0;
    
    [IDMTask.behaveMonitor doRewardForEOT:eotCode multiplier:adjustFactor];
    [IDMTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [IDMTask.dataDoc putEvent:@"extendedEOT" withData:(void *)&extendedEOTCode];
    [IDMTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, eotCode};
    [IDMTask.digitalOut outputEventNames:names withData:data];
    if (IDMTask.resetFlag) {
        [IDMUtilities reset];
        IDMTask.resetFlag = NO;
    }
    if (IDMTask.mode == kTaskStopping || IDMTask.mode == kTaskEnding) {     // Requested to stop or quit?
        IDMTask.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"IDMEndtrial";
}

- (LLState *)nextState;
{
    if (IDMTask.stimuli.targetView || !IDMTask.behaveMonitor.rewardDone) {
        return nil;
    }
    if (IDMTask.mode == kTaskIdle) {
        return [IDMTask.stateSystem stateNamed:@"IDMIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [IDMTask.stateSystem stateNamed:@"IDMIntertrial"];
    }
    else {
        return nil;
    }
}

@end
