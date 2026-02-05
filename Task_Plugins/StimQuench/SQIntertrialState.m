//
// SQIntertrialState.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "SQIntertrialState.h"
#import "SQUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation SQIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;
//    BOOL startAndTrigger = !task.dataController.usingSyntheticDevice; // synthetic: no autostart, no digital trigger

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQIntertrialMS];
    intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSQIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    SQEotCode = kEOTCorrect;                            // default eot code is correct
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (trial.optiPowerMW > [task.dataController maxMWForChannel:kOptiChannel] ||
                        trial.quenchPowerMW > [task.dataController maxMWForChannel:kQuenchChannel]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"StimQuench" informativeText:
         @"Requested power is greater than maxiumum available"];
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    LLPulseProfile *rampProfile = [[LLPulseProfile alloc] init];        // all values init to zero
    rampProfile.preDelayMS = trial.optiDelayMS;
    rampProfile.pulseRampMS = trial.optiRampMS;
    rampProfile.pulsePowerMW = trial.optiPowerMW;
    rampProfile.pulseDurationMS = trial.optiDurMS;
    LLPulseProfile *quenchProfile = [[LLPulseProfile alloc] init];      // all values init to zero
    quenchProfile.preDelayMS = trial.quenchDelayMS;
    quenchProfile.pulseDurationMS = trial.quenchDurMS;
    quenchProfile.pulsePowerMW = trial.quenchPowerMW;
    [task.dataController setupAOPulse0:rampProfile pulse1:quenchProfile];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"SQIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SQStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, repSum, preStimMaxMS, preStimMinMS;
    BlockStatus *pBS = &blockStatus;

    // first check whether we've completed a block, or completed all blocks

    [SQUtilities updateBlockStatus];
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {    // finished with a block?
        pBS->repsDoneThisBlock = 0;
        pBS->blocksDone++;
        for (sIndex = 0; sIndex < pBS->numStim; sIndex++) {
            pBS->repsRemainingEachStim[sIndex] = pBS->numRepsEachStim[sIndex];
        }
    }
    if (pBS->blocksDone >= pBS->blockLimit) {                               // finished with all blocks?
        return NO;                                                          // stop running
    }
    
    // select the stimulus to do.  Draw so odds are in proportion to the number of each stim needed

    index = rand() % (pBS->repsPerBlock - pBS->repsDoneThisBlock) + 1;
    for (sIndex = repSum = 0; sIndex < pBS->numStim; sIndex++) {
        if ((repSum += pBS->repsRemainingEachStim[sIndex]) >= index) {
            break;
        }
    }
    preStimMaxMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQPreStimMaxMSKey];
    preStimMinMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQPreStimMinMSKey];
    trial.preStimMS = preStimMinMS + ((preStimMaxMS > preStimMinMS) ? (rand() % (preStimMaxMS - preStimMinMS)) : 0);
    trial.syntheticData = task.dataController.usingSyntheticDevice;
    trial.stimulusIndex = sIndex;
    trial.contrastPC = MAX(0.0, pBS->contrastValuesPC[sIndex]);
    trial.optiPowerMW = MAX(0.0, pBS->powerValues[sIndex]);
    trial.quenchPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kSQQuenchPowerMWKey];
    trial.visualDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQVisualDurMSKey];
    trial.optiRampMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQOptiRampMSKey];
    trial.optiDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQOptiDurMSKey];
    trial.quenchDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQQuenchDurMSKey];
    trial.optiDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQOptiDelayMSKey];
    trial.quenchDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSQQuenchDelayMSKey];

    trial.syntheticData = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalInKey]
                           isEqualToString:@"Synthetic"];
    return YES;
}

@end
