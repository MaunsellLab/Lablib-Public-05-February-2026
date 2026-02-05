//
// STCIntertrialState.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "STCIntertrialState.h"
#import "STCUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation STCIntertrialState

- (void)stateAction;
{
    BOOL topup;
    long intertrialMS, intertrialJitterPC, intertrialJitterMS, preStimMinMS, preStimMaxMS;
    float topupStim, currentThreshold, maxStim, minStim;
    Quest *pQ = task.q;

    if (pQ->qConds[kQuestCondition]->trialsTotal >= [task.defaults integerForKey:kSTCTrialLimitKey]) {
        [task setMode:kTaskIdle];
        return;
    }
    intertrialMS = task.behaveMonitor.intertrialMS;
    intertrialJitterPC = task.behaveMonitor.intertrialJitterPC;
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];

    eotCode = kEOTCorrect;                              // Default eot code is correct
    task.trialStartTimeS = [LLSystemUtil getTimeS];
    preStimMinMS = [task.defaults integerForKey:kSTCPreStimMinMSKey];
    preStimMaxMS = [task.defaults integerForKey:kSTCPreStimMaxMSKey];
    STCTrial.preStimMS = preStimMinMS;
    if (preStimMaxMS > preStimMinMS) {
        STCTrial.preStimMS += (rand() % (preStimMaxMS - preStimMinMS));
    }
    STCTrial.stimulusType = [task.defaults integerForKey:kSTCStimTypeKey];

    // Determine the threshold that will be tested

    currentThreshold = task.q->thresholdEstimate[kQuestCondition];
    if (STCTrial.stimulusType == kGaborType) {                          // for visual stimulation
        minStim = [task.defaults floatForKey:kSTCMinContrastPCKey];
        maxStim = [task.defaults floatForKey:kSTCMaxContrastPCKey];
        if (isnan(currentThreshold) || currentThreshold < 0) {      // no valid threshold yet for topup stim
            topupStim = maxStim;
        }
        else {                                                      // valid threshold for topup stim
            topupStim = currentThreshold * [task.defaults floatForKey:kSTCVisTopupMultiKey];
            topupStim = MIN(topupStim, [task.defaults floatForKey:kSTCMaxContrastPCKey]);
            topupStim = MAX(topupStim, [task.defaults floatForKey:kSTCMinContrastTopupPCKey]);
        }
        topup = (rand() % 1000) < 1000.0 * [task.defaults floatForKey:kSTCVisTopupProbKey];
    }
    else {                                                          // for LED stimulation
        minStim = [task.defaults floatForKey:kSTCMinPowerMWKey];
        maxStim = [task.defaults floatForKey:kSTCMaxPowerMWKey];
        maxStim = MIN(maxStim, [task.dataController maxMWForChannel:0]);
        if (isnan(currentThreshold)) {      // no valid threshold for topup stim
            topupStim = maxStim;
        }
        else if (currentThreshold < 0) {      // no valid threshold for topup stim
            topupStim = minStim;
        }
        else {                                                      // valid threshold for topup stim
            topupStim = currentThreshold * [task.defaults floatForKey:kSTCLEDTopupMultiKey];
            topupStim = MIN(topupStim, maxStim);
            topupStim = MAX(topupStim, [task.defaults floatForKey:kSTCMinPowerTopupMWKey]);
        }
        topup = (rand() % 1000) < 1000.0 * [task.defaults floatForKey:kSTCLEDTopupProbKey];
    }
    STCTrial.stimulusValue = (topup) ? topupStim : QuestQuantile(pQ, kQuestCondition);
    STCTrial.stimulusValue = MIN(maxStim, MAX(minStim, STCTrial.stimulusValue));
    STCTrial.syntheticData = task.dataController.usingSyntheticDevice;
    STCTrial.contrastPC = (STCTrial.stimulusType == kGaborType) ? STCTrial.stimulusValue : 0;
    STCTrial.optiPowerMW = (STCTrial.stimulusType == kOptoType) ? STCTrial.stimulusValue : 0;
    STCTrial.quenchPowerMW = [task.defaults floatForKey:kSTCQuenchPowerMWKey];
    STCTrial.visualDurMS = [task.defaults integerForKey:kSTCVisualDurMSKey];
    STCTrial.optiDurMS = [task.defaults integerForKey:kSTCOptiDurMSKey];
    STCTrial.quenchDurMS = [task.defaults integerForKey:kSTCQuenchDurMSKey];
    STCTrial.optiDelayMS = [task.defaults integerForKey:kSTCOptiDelayMSKey];
    STCTrial.quenchDelayMS = [task.defaults integerForKey:kSTCQuenchDelayMSKey];

    [task.dataController setupAOPulse0MW:STCTrial.optiPowerMW duration0MS:STCTrial.optiDurMS
          delay0MS:STCTrial.optiDelayMS pulse1MW:STCTrial.quenchPowerMW duration1MS:STCTrial.quenchDurMS
          delay1MS:STCTrial.quenchDelayMS];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"STCIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh STCTrial, and not as secondary entries in the previous STCTrial.

- (LLState *)nextState;
{
    if ((task.mode == kTaskIdle) || ([LLSystemUtil timeIsPast:expireTime])) {
        return [task.stateSystem stateNamed:@"STCStarttrial"];
    }
    return nil;
}

@end
