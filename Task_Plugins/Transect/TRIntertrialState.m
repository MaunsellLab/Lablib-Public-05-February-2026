//
// TRIntertrialState.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "TRIntertrialState.h"
#import "TRUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TRIntertrialState

- (void)stateAction;
{
    task.trialStartTimeS = [LLSystemUtil getTimeS];
    long intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTRIntertrialMS];
    long intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kTRIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        long intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (trial.optiPowerMW > [task.dataController maxMWForChannel:kOptiChannel] ||
                        trial.quenchPowerMW > [task.dataController maxMWForChannel:kQuenchChannel]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"Transect" informativeText:
         @"Requested power is greater than maxiumum available"];
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    LLPulseProfile *rampProfile = [LLPulseProfile profileWithPowerMW:trial.optiPowerMW durationMS:trial.optiDurMS
                                                            delayMS:0.0];
    rampProfile.preDelayMS = trial.optiDelayMS;
    rampProfile.pulseRampMS = trial.optiRampMS;
    LLPulseProfile *quenchProfile = [LLPulseProfile profileWithPowerMW:trial.quenchPowerMW durationMS:trial.quenchDurMS
                                                            delayMS:trial.quenchDelayMS];
    [task.dataController setupAOPulse0:rampProfile pulse1:quenchProfile];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"TRIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TRStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    // first check whether we've completed a block, or completed all blocks
    [task.stimuli updateBlockStatus];
    if (trBlockStatus.stimPerBlock - trBlockStatus.stimDoneThisBlock <= 0) {    // finished with a block?
        trBlockStatus.blocksDone++;
        [task.stimuli clearDoneTable];
    }
    if (trBlockStatus.blocksDone >= trBlockStatus.blockLimit) {                // finished with all blocks?
        return NO;                                                          // stop running
    }
    StimDesc stimDesc = [task.stimuli randomStimulus];
    long preStimMaxMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTRPreStimMaxMSKey];
    long preStimMinMS = [task.defaults integerForKey:kTRPreStimMinMSKey];
    trial.preStimMS = preStimMinMS + ((preStimMaxMS > preStimMinMS) ? (rand() % (preStimMaxMS - preStimMinMS)) : 0);
    trial.syntheticData = task.dataController.usingSyntheticDevice;
    trial.topUpStimulus = stimDesc.topUpStimulus;
    trial.contrastPC = stimDesc.contrastPC;
    trial.optiPowerMW = stimDesc.powerMW;
    trial.quenchPowerMW = [task.defaults floatForKey:kTRQuenchPowerMWKey];
    trial.visualDurMS = [task.defaults integerForKey:kTRVisualDurMSKey];
    trial.optiRampMS = [task.defaults integerForKey:kTROptiRampMSKey];
    trial.optiDurMS = [task.defaults integerForKey:kTROptiDurMSKey];
    trial.quenchDurMS = [task.defaults integerForKey:kTRQuenchDurMSKey];
    trial.optiDelayMS = [task.defaults integerForKey:kTROptiDelayMSKey];
    trial.quenchDelayMS = [task.defaults integerForKey:kTRQuenchDelayMSKey];
    trial.syntheticData = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalInKey]
                           isEqualToString:@"Synthetic"];
    return YES;
}

@end
