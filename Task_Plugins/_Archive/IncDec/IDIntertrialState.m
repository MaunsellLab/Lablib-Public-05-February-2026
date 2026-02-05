//
//  IDIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDIntertrialState.h"
#import "IDUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation IDIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    trialRewardUL = 0;
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDIntertrialMS];
    intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kIDIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    eotCode = kEOTCorrect;                            // default eot code is correct
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    else {
        expireTime = [LLSystemUtil timeFromNow:intertrialMS];
        nidaqTask = [task.nidaq pairedPulsesWithChannel0:task.stimuli.rampProfile channel1:nil];
    }
}

- (NSString *)name;
{
    return @"IDIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDStarttrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime] &&
                (![[NSUserDefaults standardUserDefaults] boolForKey:kIDWaitMatlabKey] ||
                 [task.matlabController matlabCaughtUp])) {
        return [task.stateSystem stateNamed:@"IDStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, repSum, maxPreStimMS, minPreStimMS, visualDurFrames, adjustedDelayMS;
    float framesPerMS = task.stimController.frameRateHz / 1000.0;
    BlockStatus *pBS = &blockStatus;
    
    [IDUtilities updateBlockStatus];
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {    // finished with a block?
        for (sIndex = 0; sIndex < pBS->numStim; sIndex++) {               // reset repsRemaining
            pBS->repsRemainingEachValue[sIndex] = pBS->numRepsEachValue[sIndex];
        }
        pBS->repsDoneThisBlock = 0;
        pBS->blocksDone++;
    }
    if (pBS->blocksDone >= pBS->blockLimit) {                               // finished with all blocks?
        return NO;                                                          // stop running
    }
    // select a visual intensity to do. Draw so odds are in proportion to the number of each power needed
    index = rand() % (pBS->repsPerBlock - pBS->repsDoneThisBlock) + 1;
    for (sIndex = repSum = 0; sIndex < pBS->numStim; sIndex++) {
        if ((repSum += pBS->repsRemainingEachValue[sIndex]) >= index) {
            break;
        }
    }
    // load the trial structure
    maxPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMaxPreStimMSKey];
    minPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMinPreStimMSKey];
    trial.preStimMS = minPreStimMS + (rand() % MAX(1, (maxPreStimMS - minPreStimMS)));
    trial.stimIndex = sIndex;
    trial.visualBasePC = [[NSUserDefaults standardUserDefaults] floatForKey:kIDBaseContrastKey] * 100.0;
    if ([[NSUserDefaults standardUserDefaults] integerForKey:kIDStimTypeKey] == kProbe) {
        trial.powerBaseMW = 0;
    }
    else {
        trial.powerBaseMW = [[NSUserDefaults standardUserDefaults] floatForKey:kIDBasePowerMWKey];
    }
    trial.visualStimPC = trial.visualBasePC + pBS->stimContrastsPC[sIndex];
    trial.powerStimMW = trial.powerBaseMW + pBS->stimPowersMW[sIndex];
    trial.visualDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDStimDurMSKey];
    trial.powerDurMS = [[NSUserDefaults standardUserDefaults] floatForKey:kIDPulseDurMSKey];
    trial.delayMS = 0;                          // We want no real delay between visual and NIDAQ
    visualDurFrames = ceil(trial.visualDurMS * framesPerMS);
    adjustedDelayMS = [task.nidaq delayForElevationDeg:task.stimuli.backGabor.elevationDeg
                                                        stimController:task.stimController];
    if (adjustedDelayMS >= 0) {                           // video display lags NIDAQ (normal)
        trial.gaborStartFrame = 0;
        trial.gaborEndFrame = visualDurFrames;
        trial.delayOptoFromTriggerMS = adjustedDelayMS;
    }
    else {                                              // NIDAQ lags video (should never happen here)
        trial.gaborStartFrame = ceil(-adjustedDelayMS * framesPerMS);
        trial.gaborEndFrame = trial.gaborStartFrame + visualDurFrames;
        trial.delayOptoFromTriggerMS = trial.gaborStartFrame / framesPerMS + adjustedDelayMS; //add neg. delay
    }
    trial.stimEndFrame =  framesPerMS *
            ((adjustedDelayMS >= 0) ? MAX(trial.visualDurMS, trial.powerDurMS + adjustedDelayMS) :
            MAX(trial.visualDurMS - adjustedDelayMS, trial.powerDurMS));
    trial.syntheticData = task.dataController.usingSyntheticDevice;
    // All the pulse profile ramps are left at zero duration, as is the post duration (after pulse).  The opto
    // stimulus will be ramped up at the start of the trial.

    [task.stimuli.rampProfile zeroAll];
    task.stimuli.rampProfile.preRampMS = MAX(1.0, minPreStimMS / 2.0);
    task.stimuli.rampProfile.startPowerMW = 0.0;
    task.stimuli.rampProfile.prePowerMW = trial.powerBaseMW;
    [task.stimuli.pulseProfile zeroAll];
    task.stimuli.pulseProfile.startPowerMW = trial.powerBaseMW;
    task.stimuli.pulseProfile.preDelayMS = trial.delayOptoFromTriggerMS;
    task.stimuli.pulseProfile.pulsePowerMW = trial.powerStimMW;
    task.stimuli.pulseProfile.pulseDurationMS = trial.powerDurMS;
    task.stimuli.pulseProfile.postDurationMS =
        MAX([[NSUserDefaults standardUserDefaults] integerForKey:kIDRespLimitMSKey] - trial.powerDurMS, 0);
    task.stimuli.pulseProfile.postPowerMW = trial.powerBaseMW;
    task.stimuli.pulseProfile.endRampMS = 0;
    task.stimuli.pulseProfile.endPowerMW = 0.0;
    return YES;
}

@end
