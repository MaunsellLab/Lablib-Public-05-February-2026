//
// IDPEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPEndtrialState.h"
#import "IDP.h"
#import "IDPUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kSeqCorrectBeforeStep       3
#define kSeqWrongBeforeStep         1

@interface IDPEndtrialState()

@property (assign) LLReward reward;

@end

@implementation IDPEndtrialState

- (void)stateAction;
{
    EOTType eotCode;
    
    [task.stimuli stopAllStimuli];
    if (task.behaveMonitor.targetOnDayTimeS > 0) {
        long reactTimeMS = task.behaveMonitor.reactTimeMS;
        [task.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    else {
        eotCode = task.behaveMonitor.eotCode;
        // kEOTCorrect from the behaveMonitor means only that the eye got to a response window before the reaction
        // time limit. We need to decide where the response ended up. kEOTWrong means the response was early.
        // In either case, we want to work out whether the response was in the correct response window.
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            long windowIndex = task.trial.changeLoc;
            BOOL inRespWindow = [task.behaveMonitor inAnyWindow:task.respWindows firstWindowIndex:&windowIndex];
            if (!inRespWindow) {
                eotCode = kEOTBroke;            // no response window, just broke (either early or in RT window)
            }
            else if (eotCode == kEOTWrong) {
                eotCode = kEOTBroke;
                [task.dataDoc putEvent:@"stimChosen" withData:(void *)&windowIndex];
            }
            else {                              // responded to window during reaction time
                if (eotCode == kEOTCorrect && windowIndex != task.trial.changeLoc) {
                    eotCode = kEOTWrong;        // responded to wrong window
                }
                [task.dataDoc putEvent:@"stimChosen" withData:(void *)&windowIndex];
            }
        }
    }
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    long trialCertify = ([task.stimuli monitor].success) ? 0 : (0x1 << kCertifyVideoBit);
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    switch (eotCode) {
        case kEOTCorrect:
            if (trialCertify == 0) {
                [task.activeStaircase updateWithEOT:eotCode];
                NSString *key = [NSString stringWithFormat:@"IDPCurr%@CohStepPC", task.activeStaircase.name];
                [[NSUserDefaults standardUserDefaults] setFloat:task.activeStaircase.step forKey:key];
            }
            break;
        case kEOTFailed:
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kIDPMissTimeoutMSKey]];
            break;
        case kEOTWrong:
            if (trialCertify == 0) {
                [task.activeStaircase updateWithEOT:eotCode];
                NSString *key = [NSString stringWithFormat:@"IDPCurr%@CohStepPC", task.activeStaircase.name];
                [[NSUserDefaults standardUserDefaults] setFloat:task.activeStaircase.step forKey:key];
            }
            // fall through
        case kEOTBroke:
        default:
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kIDPErrorTimeoutMSKey]];
            [task playSoundNamed:@"wrong"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, eotCode};
    [task.digitalOut outputEventNames:names withData:data];
    if (task.resetFlag) {
        [IDPUtilities reset];
        task.resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit?
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"IDPEndtrial";
}

- (LLState *)nextState;
{
    if (task.stimuli.targetOn || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"IDPIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"IDPIntertrial"];
    }
    else {
        return nil;
    }
}

@end
