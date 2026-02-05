//
// STCEndtrialState.m
//
// Copyright 2018-2026 All rights reserved.
//

#import "STCEndtrialState.h"
#import "STCUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kRTAllowanceMS  200

@interface STCEndtrialState()

@property (assign) LLReward reward;

@end

@implementation STCEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
    }
    return self;
}

- (void)stateAction
{
    long trialCertify;
    
    [task.stimuli stopAllStimuli];
    [task.dataController stopScanOfType:kAnalogOutputType];
    [task.dataController setAOPowerToMinimum];                   // includes a NIDAQ stop

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct STCTrial,
    // but the STCTrial will be done over.  Other computer checks can be added here.
    
    double endTimeS = [LLSystemUtil getTimeS];
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    if (task.mode != kTaskIdle) {
        eotCode = task.behaveMonitor.eotCode;                         // compute RT and trial end
    }
    long reactTimeMS = [task.behaveMonitor reactTimeMS];
    
    switch (eotCode) {
        case kEOTCorrect:                                                       // hit
            expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kSTCPostResponseMSKey]];
            [self updateTrial:(trialCertify == 0) result:YES];
            break;
        case kEOTFailed:                                                        // miss
            [task playSoundNamed:@"failed"];
            expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kSTCPostResponseMSKey] +
                          [task.defaults integerForKey:kSTCMissTimeoutMSKey]];
           [self updateTrial:(trialCertify == 0) result:NO];
            break;
        case kEOTWrong:                                                          // false alarm
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:kSTCPostResponseMSKey] +
                          [task.defaults integerForKey:kSTCErrorTimeoutMSKey]];
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            expireTime = [LLSystemUtil timeFromNow:0];
           [task playSoundNamed:@"broke"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    float minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, (task.behaveMonitor.intertrialMS +
                                        task.behaveMonitor.settleMS + STCTrial.preStimMS + kRTAllowanceMS) / 1000.0);
    float minRunTimeS = [task.defaults floatForKey:kSTCMinRunTimeS] + minTrialTimeS;
    float totalRunTimeS = [task.defaults floatForKey:kSTCTotalRunTimeS] + endTimeS - task.trialStartTimeS;
    [task.defaults setFloat:minRunTimeS forKey:kSTCMinRunTimeS];
    [task.defaults setFloat:totalRunTimeS forKey:kSTCTotalRunTimeS];

    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.digitalOut outputEventName:@"trialCertify" withData:trialCertify];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    [task.synthDataDevice doLeverUp];
}

- (NSString *)name;
{
    return @"STCEndtrial";
}

- (LLState *)nextState;
{    
    if ([LLSystemUtil timeIsPast:expireTime] && task.behaveMonitor.rewardDone) {
        return [task.stateSystem stateNamed:@"STCCloseTrial"];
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
    Quest *pQ = task.q;
    Quest tempQ = *task.q;
    QuestResults qResults;

    qResults.valid = valid;
    if (valid) {
        QuestUpdate(pQ, kQuestCondition, STCTrial.stimulusValue, correct);
        pQ->thresholdEstimate[kQuestCondition] = QuestMean(pQ, kQuestCondition);
        if (isnan(pQ->thresholdEstimate[kQuestCondition])) {
            pQ->thresholdEstimate[kQuestCondition] = QuestMean(&tempQ, kQuestCondition);
        }
    }
    qResults.trials = pQ->qConds[kQuestCondition]->trialsTotal;
    qResults.threshold = pQ->thresholdEstimate[kQuestCondition];
    qResults.confidenceInterval = q_error(pQ->qConds[kQuestCondition]);
    [task.dataDoc putEvent:@"questResults" withData:(void *)&qResults];
}

@end
