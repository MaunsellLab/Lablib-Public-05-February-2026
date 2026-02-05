//
//  MTCEndtrialState.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCEndtrialState.h"
#import "MTC.h"
#import "MTCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@interface MTCEndtrialState()

@property (assign) LLReward reward;

@end

@implementation MTCEndtrialState

- (void)stateAction;
{
    EOTType eotCode;
    ExtendedEOTType extendedEOTCode;
    
    [task.stimuli stopAllStimuli];
    if (task.stimuli.targetOnFrame > 0) {
        [task.stimuli displayTarget];
    }
    if (task.behaveMonitor.targetOnDayTimeS > 0) {
        long reactTimeMS = task.behaveMonitor.reactTimeMS;
        [task.dataDoc putEvent:@"reactTimeMS" withData:&reactTimeMS];
    }
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        extendedEOTCode = (ExtendedEOTType)kEOTQuit;
    }
    else if (task.trial.catchTrial) {
        eotCode = task.behaveMonitor.eotCode;
        extendedEOTCode = (ExtendedEOTType)task.behaveMonitor.eotCode;
        if (task.stimuli.targetOnFrame >= 0 && eotCode != kEOTIgnored) {
            eotCode = kEOTCorrect;
            extendedEOTCode = (ExtendedEOTType)kEOTCorrect;
        }
        else if (eotCode == kEOTIgnored) {
        }
        else if (eotCode == kEOTWrong) {
            eotCode = kEOTBroke;
            extendedEOTCode = (ExtendedEOTType)kEOTBroke;
        }
    }
    else {
        eotCode = task.behaveMonitor.eotCode;
        extendedEOTCode = (ExtendedEOTType)eotCode;
        // kEOTCorrect or kEOTWrong from the behaveMonitor means only that the eye left the fixation window
        // before or after the target appeared, respectively. We need to decide where the saccade ended up.
        if (eotCode == kEOTCorrect || eotCode == kEOTWrong) {
            long windowIndex = task.trial.targetLoc;
            BOOL inRespWindow = [task.behaveMonitor inAnyWindow:task.respWindows firstWindowIndex:&windowIndex];
            if (!inRespWindow) {
                eotCode = kEOTBroke;            // no response window, just broke (either early or in RT window)
                extendedEOTCode = (ExtendedEOTType)kEOTBroke;
            }
            else if (eotCode == kEOTWrong) {
                extendedEOTCode = kEOTEarly;    // went to a window early
                [task.dataDoc putEvent:@"stimChosen" withData:(void *)&windowIndex];
            }
            else {
                if (eotCode == kEOTCorrect && windowIndex != task.trial.targetLoc) {
                    eotCode = kEOTWrong;
                    extendedEOTCode = (ExtendedEOTType)kEOTWrong;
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
            if (task.trial.instructTrial) {
                task.pBS->instructDone++;
            }
            else {
                [self updateTrial:(trialCertify == 0) result:YES];
                if (trialCertify == 0) {
                    [task.stimuli tallyStimuli];                    // Tally on catch trials as well
                }
            }
            [task.diagnosticsController addStimList:task.stimuli.stimList trialDesc:task.trial];
            break;
        case kEOTFailed:
            if (task.trial.instructTrial) {
                task.pBS->instructDone++;
            }
            else {
                [self updateTrial:(trialCertify == 0) result:NO];
            }
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kMTCMissTimeoutMSKey]];
            break;
        case kEOTWrong:
            if (task.trial.instructTrial && extendedEOTCode == kEOTEarly) {
                task.pBS->instructDone++;
            }
            // FALL THROUGH
        case kEOTBroke:
        default:
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kMTCErrorTimeoutMSKey]];
            [task playSoundNamed:@"wrong"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [[task dataDoc] putEvent:@"extendedEOT" withData:(void *)&extendedEOTCode];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, eotCode};
    [task.digitalOut outputEventNames:names withData:data];
    if (resetFlag) {
        [MTCUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"MTCEndtrial";
}

- (LLState *)nextState;
{
    if (task.stimuli.targetOn || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"MTCIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MTCIntertrial"];
    }
    else {
        return nil;
    }
}

/* Update the Quest values.  Quest performa very poorly if the false alarm rate (gamma) is set to zero.  Apparently
 this makes it easy for the PDF to be zero everywhere, something from which Quest cannot recover.  I did not sort
 out the algorithm in detail, but tracked the problem down to this.  The heart of the problem is in
 void _UpdateCond(register QCondition *qc, int index, int r) in q_updateCond.m.  If gamma is zero, then the arrays in
 qc->pResponse are sigmoids from 0 to 1 (or 1 to 0).  _UpdateCond multiplies the PDF (in qc->p) by qc->pResponse
 to update it.  If the PDF becomes narrow (locally non-zero), then it is easy for an update to set qc->p entirely
 to zero.  As far as I can tell, this never happens when gamma is non-zero, because then qc->pResponses never goes
 to zero, and the PDF remains positive over at least half its range.  JHRM 180225
 */

- (void)updateTrial:(BOOL)valid result:(BOOL)correct;
{
    Quest *pQ = &task.q[task.trial.targetLoc];
    QuestResults qResults;
    
    qResults.valid = valid;
    if (valid) {
        QuestUpdate(pQ, kQuestCondition, task.trial.directionChangeDeg, correct);
        pQ->thresholdEstimate[kQuestCondition] = QuestMean(pQ, kQuestCondition);
        if (isnan(pQ->thresholdEstimate[kQuestCondition])) {
            pQ->thresholdEstimate[kQuestCondition] = QuestMean(pQ, kQuestCondition);
        }
    }
    qResults.trials = pQ->qConds[kQuestCondition]->trialsTotal;
    qResults.threshold = pQ->thresholdEstimate[kQuestCondition];
    qResults.confidenceInterval = q_error(pQ->qConds[kQuestCondition]);
    [task.dataDoc putEvent:@"questResults" withData:(void *)&qResults];
}

@end
