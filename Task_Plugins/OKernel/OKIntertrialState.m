//
// OKIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKIntertrialState.h"
#import "OKUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OKIntertrialState

- (void)stateAction;
{
    long intertrialJitterMS, adjustedDelayMS;
    float pulsePowerMW, maxPowerMW;

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    maxPowerMW = [task.dataController maxMWForChannel:0];
    if (maxPowerMW >= 0) {
        pulsePowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kOKMeanPowerMWKey];
        if (pulsePowerMW > maxPowerMW) {
            [LLSystemUtil runAlertPanelWithMessageText:@"OKernel" informativeText:
             [NSString stringWithFormat:@"Requested power (%.3f) is greater than maxiumum available (%.3f",
                                                pulsePowerMW, maxPowerMW]];
             task.mode = kTaskIdle;                    // all blocks have been done
             return;
        }
    }
    long intertrialMS = task.behaveMonitor.intertrialMS;
    long intertrialJitterPC = task.behaveMonitor.intertrialJitterPC;
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;                          // default eot code is correct
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                      // all blocks have been done
        return;
    }
    [task.stimuli backgroundNormal];                // go to normal display background for trial

    profile = [[LLNoiseProfile alloc] init];
    adjustedDelayMS = [task.stimController delayForElevationDeg:task.stimuli.gabor.elevationDeg];
    profile.zeroTimeMS = trial.gaborStartFrame * 1000.0 / task.stimController.frameRateHz + adjustedDelayMS;
    profile.pulseDurMS = [task.defaults integerForKey:kOKPulseDurMSKey];
    profile.preRampDurMS = 200;
    profile.maxStimDurMS = [task.defaults floatForKey:kOKPreStimMaxMSKey] + task.behaveMonitor.reactMS;
    [task.dataController setupAONoise:profile meanPowerMW:trial.meanPowerMW
                                                        pulseContrast:trial.pulseContrast outputRateHz:1000.0];
}

- (NSString *)name;
{
    return @"OKIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    long index, sIndex, oIndex, repSum, preStimMaxMS, preStimMinMS, visualDurFrames;
    float framesPerMS = task.stimController.frameRateHz / 1000.0;
    BOOL stillLooking = YES;

    [OKUtilities updateBlockStatus];
    if (blockStatus.repsPerBlock < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"OKIntertrialState"
            informativeText:@"You have specified no repeats for all stim/no-stim trial. Please fix this in the Stimulus dialog."];
        return NO;
    }
    if (blockStatus.numVisualStim < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"OKIntertrialState"
                    informativeText:@"You have specified 0 visual stimulus types. Please fix this in the Stimulus dialog."];
        return NO;
    }
    // if we're finished with a block, increment and reset counters
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {
        for (sIndex = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
            for (oIndex = 0; oIndex < kMaxOptoType; oIndex++) {
                blockStatus.repsRemainingEachValue[sIndex][oIndex] = blockStatus.numRepsEachValue[sIndex][oIndex];
            }
        }
        blockStatus.repsDoneThisBlock = 0;
        blockStatus.blocksDone++;
    }
    // if we're all done with collecting blocks, return now
    if (blockStatus.blocksDone >= blockStatus.blockLimit) {                           // finished with all blocks?
        return NO;                                                          // stop running
    }
    // select a visual instensity to do. Draw so odds are in proportion to the number of each power needed
    index = rand() % MAX(1, blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock) + 1;
    for (sIndex = repSum = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
        for (oIndex = 0; oIndex < kMaxOptoType; oIndex++) {
            if ((repSum += blockStatus.repsRemainingEachValue[sIndex][oIndex]) >= index) {
                stillLooking = NO;
                break;
            }
        }
        // need to break out one more level
        if (!stillLooking) {
            break;
        }
    }
    // load the trial structure
    trial.optoIndex = oIndex;
    trial.meanPowerMW = (trial.optoIndex == kNoOpto) ? 0.0 : [task.defaults floatForKey:kOKMeanPowerMWKey];
    preStimMaxMS = [task.defaults integerForKey:kOKPreStimMaxMSKey];
    preStimMinMS = [task.defaults integerForKey:kOKPreStimMinMSKey];
    trial.preStimMS = preStimMinMS + (rand() % MAX(1, (preStimMaxMS - preStimMinMS)));
    trial.visualStimType = blockStatus.visualStimType;
    trial.visualStimIndex = sIndex;
    trial.visualStimValue = MAX(0.0, blockStatus.stimValues[sIndex]);
    trial.visualDurMS = [task.defaults integerForKey:kOKStimDurMSKey];
    trial.visualRampDurMS = [task.defaults integerForKey:kOKRampDurMSKey];

    trial.pulseContrast = [task.defaults floatForKey:kOKPulseContrastKey];
    trial.pulseDurMS = [task.defaults floatForKey:kOKPulseDurMSKey];
    visualDurFrames = ceil(trial.visualDurMS * framesPerMS);
    if (trial.visualStimType == kLEDType) {                 // if LED stim, frame offsets are all moot
        trial.gaborStartFrame = trial.gaborEndFrame = 0;    // not used
        trial.visualRampDurMS = 0;                          // no support for LED ramp (as yet)
    }
    else {                                                  // Gabor visual stimulus
        trial.delayLEDFromTriggerMS = 0;                    // not used for video stimulus
        trial.gaborStartFrame = ceil(trial.preStimMS * framesPerMS);                // round up to frame
        task.behaveMonitor.diodeDelayMS = trial.gaborStartFrame / framesPerMS;      // notify behave monitor
        trial.preStimMS = ceil(trial.gaborStartFrame / framesPerMS);
        trial.gaborEndFrame = trial.gaborStartFrame + visualDurFrames;
        trial.gaborRampEndFrame = trial.gaborStartFrame + (trial.gaborEndFrame - trial.gaborStartFrame) *
                                                MIN(1.0, MAX(0.0, (float)trial.visualRampDurMS / trial.visualDurMS));
    }
    trial.syntheticData = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalInKey]
                           isEqualToString:@"Synthetic"];
    trial.syntheticDigitalOutput = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalOutKey]
                           isEqualToString:@"Synthetic"];
    return YES;
}

@end
