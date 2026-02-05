//
//  TPIntertrialState.m
//  Experiment
//
//  Copyright (c) 2017-2020 All rights reserved.
//

#import "TPIntertrialState.h"
#import "TPUtilities.h"

@implementation TPIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;
    float pulsePower1PMW, pulsePower2PMW, maxPowerMW, pulseDurMS, pulseDelayMS;
    BOOL startAndTrigger = !task.dataController.usingSyntheticDevice;   // synthetic data: !autostart, !digital trigger

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    trialRewardUL = 0;
    maxPowerMW = [task.nidaq maximumMWForChannel:0];
    if (maxPowerMW > 0) {
        pulsePower1PMW = [[NSUserDefaults standardUserDefaults] floatForKey:kTP1PPulsePowerMWKey];
        if (pulsePower1PMW > maxPowerMW) {
            [LLSystemUtil runAlertPanelWithMessageText:@"TPOP" informativeText:
            [NSString stringWithFormat:@"Requested power (%.3f) is greater than maxiumum available (%.3f)",
                                                pulsePower1PMW, maxPowerMW]];
            task.mode = kTaskIdle;                    // all blocks have been done
            return;
        }
    }
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTPIntertrialMS];
    intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kTPIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;                            // default eot code is correct
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (trial.primaryStimType == kOnePhoton) {
        pulsePower1PMW = trial.primaryStimValue;
    }
    else if (trial.probeStimType == kOnePhoton) {
        pulsePower1PMW = trial.probeStimValue;
    }
    else {
        pulsePower1PMW = 0.0;
    }
    pulsePower2PMW = (trial.probeStimType == kTwoPhoton) ? trial.probeStimValue : 0.0;
    pulseDurMS = [[NSUserDefaults standardUserDefaults] floatForKey:kTP1PPulseDurMSKey];
    pulseDelayMS = [[NSUserDefaults standardUserDefaults] floatForKey:kTP1PPulseDelayMSKey];
    if (trial.primaryStimType == kOnePhoton || trial.probeStimType != kNoProbe) {
        NSLog(@"1P Power %.2f 2P Power %.2f", pulsePower1PMW, pulsePower2PMW);
        nidaqTask = [task.nidaq pairedPulsesWithPulse0MW:pulsePower1PMW duration0MS:pulseDurMS delay0MS:pulseDelayMS
            pulse1MW:pulsePower2PMW duration1MS:pulseDurMS delay1MS:0.0 autoStart:startAndTrigger
            digitalTrigger:startAndTrigger];
    }
    [task.dataController startDevice];
}

- (NSString *)name;
{
    return @"TPIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"TPStarttrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TPStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, pIndex, repSum, maxPreStimMS, minPreStimMS;
    BOOL stillLooking = YES;
    BlockStatus *pBS = &blockStatus;
    
    [TPUtilities updateBlockStatus];
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {    // finished with a block?
        pBS->repsDoneThisBlock = 0;
        pBS->blocksDone++;
        for (sIndex = 0; sIndex < pBS->numStim; sIndex++) {
            pBS->repsRemainingEachStim[0][sIndex] = pBS->numRepsEachStim[sIndex];
            if (pBS->probeStimType != kNoProbe) {
                pBS->repsRemainingEachStim[1][sIndex] = pBS->numRepsEachStim[sIndex];
            }
        }
    }
    if (pBS->blocksDone >= pBS->blockLimit) {                               // finished with all blocks?
        return NO;                                                          // stop running
    }
    
    // select the stimulation to do.  Draw so odds are in proportion to the number of each contrast needed

    trial.primaryStimType = pBS->primaryStimType;
    index = rand() % (pBS->repsPerBlock - pBS->repsDoneThisBlock) + 1;
    for (sIndex = pIndex = repSum = 0; sIndex < pBS->numStim; sIndex++) {
        for (pIndex = 0; pIndex < 2; pIndex++) {
            if ((repSum += pBS->repsRemainingEachStim[pIndex][sIndex]) >= index) {
                stillLooking = NO;
                break;
            }
        }
        if (!stillLooking) {
            break;
        }
    }
    trial.primaryStimIndex = sIndex;
    trial.primaryStimValue = MAX(0.0, pBS->stimValues[sIndex]);
    trial.probeTrial = pIndex;
    trial.probeStimType = (trial.probeTrial) ? pBS->probeStimType : kNoProbe;
    switch (pBS->probeStimType) {
        case kOnePhoton:
            trial.probeStimValue = [[NSUserDefaults standardUserDefaults] floatForKey:kTP1PPulsePowerMWKey];
            break;
        case kTwoPhoton:
            trial.probeStimValue = [[NSUserDefaults standardUserDefaults] floatForKey:kTP2PPulsePowerMWKey];
            break;
        case kNoProbe:
        default:
            trial.probeStimValue = 0.0;
            break;
    }
    maxPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTPMaxPreStimMSKey];
    minPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTPMinPreStimMSKey];
    trial.preStimMS = minPreStimMS + (rand() % (maxPreStimMS - minPreStimMS));
    return YES;
}

@end
