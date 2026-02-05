//
// OTIntertrialState.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "OTIntertrialState.h"
#import "OTUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OTIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;

    OTTask.trialStartTimeS = [LLSystemUtil getTimeS];
    intertrialMS = [OTTask.defaults integerForKey:kOTIntertrialMS];
    intertrialJitterPC = [OTTask.defaults integerForKey:kOTIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    if (![self selectTrial]) {
        OTTask.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (OTTask.pT->optoPowerMW > [OTTask.dataController maxMWForChannel:0]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"OptoTrain" informativeText:
                                @"Requested power is greater than maxiumum available"];
        OTTask.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    OptoTrainData trainData = *[OTTask.stimuli.optoTrain trainData];
    trainData.pulsePowerMW = OTTask.pT->optoPowerMW;
    [OTTask.stimuli setDiodeGate:kGateLow leverGate:kGateLow];
    [OTTask.dataController setupAOOptoTrain:trainData];
    [OTTask.dataController startDevices];
}

- (NSString *)name;
{
    return @"OTIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (OTTask.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [OTTask.stateSystem stateNamed:@"OTStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    // first check whether we've completed a block, or completed all blocks
    [OTUtilities updateBlockStatus];
    if (OTTask.pBS->repsPerBlock < 1) {
        [LLSystemUtil runAlertPanelWithMessageText:@"OptoTrain Configuration Error" informativeText:
                                        @"You must specify at least one trial per block"];
        return NO;                                                          // stop running
    }
    
    if (OTTask.pBS->repsPerBlock - OTTask.pBS->repsDoneThisBlock <= 0) {    // finished with a block?
        OTTask.pBS->repsDoneThisBlock = 0;
        OTTask.pBS->blocksDone++;
        BlockStatus bStatus = *OTTask.pBS;
        for (long sIndex = 0; sIndex < OTTask.pBS->numStim; sIndex++) {
            bStatus.repsRemainingEachStim[kNoOptoStim][sIndex] = bStatus.numRepsEachStim[kNoOptoStim][sIndex];
            bStatus.repsRemainingEachStim[kOptoStim][sIndex] = bStatus.numRepsEachStim[kOptoStim][sIndex];
        }
        *OTTask.pBS = bStatus;
    }
    if (OTTask.pBS->blocksDone >= OTTask.pBS->blockLimit) {                               // finished with all blocks?
        return NO;                                                          // stop running
    }
    
    // select the stimulus to do.  Draw so odds are in proportion to the number of each stim needed
    long repSum, stimIndex;
    OptoTypes optoIndex = kNoOptoStim;
    BOOL done = NO;
    long index = rand() % (OTTask.pBS->repsPerBlock - OTTask.pBS->repsDoneThisBlock) + 1;
    for (stimIndex = repSum = 0; stimIndex < OTTask.pBS->numStim && !done; stimIndex++) {
        for (optoIndex = kNoOptoStim; optoIndex < kNumOptoTypes; optoIndex++) {
            if ((repSum += OTTask.pBS->repsRemainingEachStim[optoIndex][stimIndex]) >= index) {
                done = YES;
                break;
            }
        }
    }
    long preStimMaxMS = [OTTask.defaults integerForKey:kOTPreStimMaxMSKey];
    long preStimMinMS = [OTTask.defaults integerForKey:kOTPreStimMinMSKey];
    OTTask.pT->preStimMS = preStimMinMS + ((preStimMaxMS > preStimMinMS) ? (rand() % (preStimMaxMS - preStimMinMS)) : 0);
    OTTask.pT->syntheticData = OTTask.dataController.usingSyntheticDevice;
    OTTask.pT->stimulusIndex = --stimIndex;
    OTTask.pT->optoIndex = optoIndex;
    OTTask.pT->contrastPC = MAX(0.0, OTTask.pBS->contrastValuesPC[stimIndex]);
    OTTask.pT->optoPowerMW = MAX(0.0, (OTTask.pT->optoIndex == kNoOptoStim) ? 0.0 : OTTask.pBS->powerValues[stimIndex]);
    OTTask.pT->visualDurMS = [OTTask.defaults integerForKey:kOTVisualDurMSKey];
    return YES;
}

@end
