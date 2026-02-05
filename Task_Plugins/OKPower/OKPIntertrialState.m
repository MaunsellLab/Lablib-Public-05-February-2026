//
// OKPIntertrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKPIntertrialState.h"
#import "OKPUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OKPIntertrialState

- (id)init;
{
    if ((self = [super init]) != nil) {
        optoKeys[kOptoLoMW] = kOKPLoMeanPowerMWKey;
        optoKeys[kOptoHiMW] = kOKPHiMeanPowerMWKey;
    }
    return self;
}

- (void)stateAction;
{
    long intertrialJitterMS, adjustedDelayMS;
    float pulsePowerMW, maxPowerMW;

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    maxPowerMW = [task.dataController maxMWForChannel:0];
    if (maxPowerMW >= 0) {
        pulsePowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:optoKeys[trial.optoIndex]];
        if (pulsePowerMW > maxPowerMW) {
            [LLSystemUtil runAlertPanelWithMessageText:@"OKPower" informativeText:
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
    profile.pulseDurMS = [task.defaults integerForKey:kOKPPulseDurMSKey];
    profile.preRampDurMS = 200;
    profile.maxStimDurMS = [task.defaults floatForKey:kOKPPreStimMaxMSKey] + task.behaveMonitor.reactMS;
    [task.dataController setupAONoise:profile meanPowerMW:trial.meanPowerMW
                                                        pulseContrast:trial.pulseContrast outputRateHz:1000.0];
}

- (NSString *)name;
{
    return @"OKPIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKPIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OKPStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, oIndex, repSum, preStimMaxMS, preStimMinMS, visualDurFrames;
    float framesPerMS = task.stimController.frameRateHz / 1000.0;
    BOOL stillLooking = YES;

    [OKPUtilities updateBlockStatus];
    if (blockStatus.numVisualStim < 1) {
        return NO;
    }
    // if we're finished with a block, increment and reset counters
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {
        for (sIndex = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
            for (oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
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
        for (oIndex = 0; oIndex < kNumOptoMW; oIndex++) {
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
    trial.meanPowerMW = (trial.optoIndex == 0) ? 0.0 : [task.defaults floatForKey:optoKeys[trial.optoIndex]];
    preStimMaxMS = [task.defaults integerForKey:kOKPPreStimMaxMSKey];
    preStimMinMS = [task.defaults integerForKey:kOKPPreStimMinMSKey];
    trial.preStimMS = preStimMinMS + (rand() % MAX(1, (preStimMaxMS - preStimMinMS)));
    trial.visualStimIndex = sIndex;
    trial.visualStimValue = MAX(0.0, blockStatus.stimValues[sIndex]);
    trial.visualDurMS = [task.defaults integerForKey:kOKPStimDurMSKey];
    trial.visualRampDurMS = [task.defaults integerForKey:kOKPRampDurMSKey];

    trial.pulseContrast = [task.defaults floatForKey:kOKPPulseContrastKey];
    trial.pulseDurMS = [task.defaults floatForKey:kOKPPulseDurMSKey];
    visualDurFrames = ceil(trial.visualDurMS * framesPerMS);
    trial.delayLEDFromTriggerMS = 0;                    // not used for video stimulus
    trial.gaborStartFrame = ceil(trial.preStimMS * framesPerMS);                // round up to frame
    task.behaveMonitor.diodeDelayMS = trial.gaborStartFrame / framesPerMS;      // notify behave monitor
    trial.preStimMS = ceil(trial.gaborStartFrame / framesPerMS);
    trial.gaborEndFrame = trial.gaborStartFrame + visualDurFrames;
    trial.gaborRampEndFrame = trial.gaborStartFrame + (trial.gaborEndFrame - trial.gaborStartFrame) *
                                            MIN(1.0, MAX(0.0, (float)trial.visualRampDurMS / trial.visualDurMS));
    trial.syntheticData = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalInKey]
                           isEqualToString:@"Synthetic"];
    trial.syntheticDigitalOutput = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalOutKey]
                           isEqualToString:@"Synthetic"];
    return YES;
}

@end
