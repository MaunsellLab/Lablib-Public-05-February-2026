//
//  OPIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPIntertrialState.h"
#import "OPUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OPIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;
    float pulsePowerMW, maxPowerMW;

    task.trialStartTimeS = [LLSystemUtil getTimeS];
//    trialRewardUL = 0;
    maxPowerMW = [task.nidaq maximumMWForChannel:0];
    if (maxPowerMW >= 0) {
        pulsePowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kOPPulsePowerMWKey];
        if (pulsePowerMW > maxPowerMW) {
            [LLSystemUtil runAlertPanelWithMessageText:@"OptiPulse" informativeText:
             [NSString stringWithFormat:@"Requested power (%.3f) is greater than maxiumum available (%.3f",
                                                pulsePowerMW, maxPowerMW]];
             task.mode = kTaskIdle;                    // all blocks have been done
             return;
        }
    }
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOPIntertrialMS];
    intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kOPIntertrialJitterPCKey];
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
    
    // When we use a digital trigger, we want to start (prepare) the output.  It won't actually begin outputting
    // until we get the trigger. We alway autostart when we use a digital trigger. 

    // set up the nidaq to use the correct digital trigger and then load the task
    
    task.nidaqTask = [task.nidaq pairedPulsesWithPulse0MW:trial.powerMW duration0MS:trial.pulseDurMS
                delay0MS:trial.delayOptoFromTriggerMS
                pulse1MW:(trial.visualStimType == kGaborType) ? 0 : trial.visualStimValue
                duration1MS:trial.visualDurMS delay1MS:trial.delayLEDFromTriggerMS];
}

- (NSString *)name;
{
    return @"OPIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, repSum, maxPreStimMS, minPreStimMS, visualDurFrames, adjustedDelayMS;
    long dIndex = 0;
    float framesPerMS = task.stimController.frameRateHz / 1000.0;
    BOOL stillLooking = YES;

    [OPUtilities updateBlockStatus];
    // if we're finished with a block, increment and reset counters
    if (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock <= 0) {
        for (sIndex = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
            for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
                blockStatus.repsRemainingEachValue[sIndex][dIndex] = blockStatus.numRepsEachValue[sIndex];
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
    index = rand() % (blockStatus.repsPerBlock - blockStatus.repsDoneThisBlock) + 1;
    for (sIndex = repSum = 0; sIndex < blockStatus.numVisualStim; sIndex++) {
        for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
            if ((repSum += blockStatus.repsRemainingEachValue[sIndex][dIndex]) >= index) {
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
    trial.delayIndex = dIndex;
    trial.powerMW = (trial.delayIndex == 0) ?
                                        0.0 : [[NSUserDefaults standardUserDefaults] floatForKey:kOPPulsePowerMWKey];
    maxPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOPMaxPreStimMSKey];
    minPreStimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOPMinPreStimMSKey];
    trial.preStimMS = minPreStimMS + (rand() % MAX(1, (maxPreStimMS - minPreStimMS)));
    trial.visualStimType = blockStatus.visualStimType;
    trial.visualStimIndex = sIndex;
    trial.visualStimValue = MAX(0.0, blockStatus.stimValues[sIndex]);
    trial.visualDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOPStimDurMSKey];
    trial.visualRampDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOPRampDurMSKey];
    trial.delayMS = blockStatus.delaysMS[dIndex];

    adjustedDelayMS = trial.delayMS + [task.nidaq delayForElevationDeg:task.stimuli.gabor.elevationDeg
                                                        stimController:task.stimController];
    // Day-Cooney the delay to align visual delay with the NIDAQ

    NSLog(@"Digital delay %ld Photodiode Delay %ld, adjustedDelay %ld",
          [[NSUserDefaults standardUserDefaults] integerForKey:kLLDigitalOutDelayMSKey],
          [[NSUserDefaults standardUserDefaults] integerForKey:kLLPhotodiodeDelayMSKey], adjustedDelayMS);

    trial.pulseDurMS = [[NSUserDefaults standardUserDefaults] floatForKey:kOPPulseDurMSKey];
    visualDurFrames = ceil(trial.visualDurMS * framesPerMS);
    if (trial.visualStimType == kLEDType) {                     // if LED stim, frame offsets are all moot
        trial.gaborStartFrame = trial.gaborEndFrame = 0;    // not used
        trial.visualRampDurMS = 0;                          // no support for LED ramp (as yet)
        if (adjustedDelayMS >= 0) {                           // opto follows LED
            trial.delayLEDFromTriggerMS = 0;
            trial.delayOptoFromTriggerMS = adjustedDelayMS;
        }
        else {
            trial.delayLEDFromTriggerMS = -adjustedDelayMS;   // LED follows opto
            trial.delayOptoFromTriggerMS = 0;
        }
    }
    else {
        trial.delayLEDFromTriggerMS = 0;                    // not used for video stimulus
        if (adjustedDelayMS >= 0) {                           // opto follows video
            trial.gaborStartFrame = 0;
            trial.gaborEndFrame = visualDurFrames;
            trial.delayOptoFromTriggerMS = adjustedDelayMS;
        }
        else {                                              // video follows opto
            trial.gaborStartFrame = ceil(-adjustedDelayMS * framesPerMS);
            trial.gaborEndFrame = trial.gaborStartFrame + visualDurFrames;
            trial.delayOptoFromTriggerMS = trial.gaborStartFrame / framesPerMS + adjustedDelayMS; //add neg. delay
        }
        trial.gaborRampEndFrame = trial.gaborStartFrame + (trial.gaborEndFrame - trial.gaborStartFrame) *
                                                MIN(1.0, MAX(0.0, (float)trial.visualRampDurMS / trial.visualDurMS));
    }

//    NSLog(@"Digital: delayOptoFromTriggerMS %ld", trial.delayOptoFromTriggerMS);
//    NSLog(@"gaborStart %ld, gaborEnd %ld, visualRampDurMS %ld, visualDurMS %ld gaborRampEnd %ld",
//          trial.gaborStartFrame, trial.gaborEndFrame, trial.visualRampDurMS, trial.visualDurMS, trial.gaborRampEndFrame);

    trial.stimEndFrame =  ((trial.delayMS >= 0) ?
            MAX(trial.gaborEndFrame, ceil((trial.pulseDurMS + trial.delayMS) * framesPerMS)) :
            MAX(trial.gaborEndFrame, ceil(trial.pulseDurMS * framesPerMS)));
    trial.syntheticData = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalInKey]
                           isEqualToString:@"Synthetic"];
    trial.syntheticDigitalOutput = [[task.dataController nameOfDeviceForDataOfType:kLLDataDeviceDigitalOutKey]
                           isEqualToString:@"Synthetic"];
    return YES;
}

@end
