//
// ARFIntertrialState.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFIntertrialState.h"
#import "ARFUtilities.h"

@implementation ARFIntertrialState

- (void)stateAction {

    long intertrialMS; //, intertrialJitterPC, intertrialJitterMS;
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFIntertrialMSKey];
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;							// default eot code is correct
    
	//incompleteCode = -1;                            // default is not an incomplete trial
    //isSaccadeEarly = NO;
    //isSaccadeTooFast = NO;
    
    //NSLog(@"selectTrial =  %hhd", [self selectTrial]);
    if (![self selectTrial]) {
        [task setMode:kTaskIdle];					// all blocks have been done
        return;
    }
    [[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
    
    // update the fixtation
    //[stimuli makeStimuli:&trial];
    [fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:ARFFixWindowWidthDegKey] / 2.0];
    [task.dataController startDevices];
}

- (NSString *)name {

    return @"ARFIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskStopping) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"ARFEndtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"ARFStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    PulseTrainData *pTrain;
    long nToneRepsRemaining, nLaserRepsRemaining, nToneLaserRepsRemaining, nTotalRepsRemaining, nTotalRepsThisBlock, repChosen;//, currentSum;//, fixateMS, fixJitterMS, fixJitterPC;
    
    BlockStatus *pBS = &blockStatus;
    
    // Check that the user hasn't changed any of the entries affecting block size
    [ARFUtilities updateBlockStatus];
    
    // fixation
    //fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateMSKey];
    //fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:ARFFixateJitterPCKey];
    //if (fixJitterPC > 0){
    //    fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
    //    fixateMS += rand() % (fixJitterMS + 1);
   // }
    //trial.fixateMS = fixateMS;

    
    // Redo previous trial?
    
    //trial.redoingError = redoError;
    //trial.redoingIncomplete = redoIncomplete;
    //if (trial.redoingIncomplete || trial.redoingError) {
    //    return YES;
    //}
    
    trial.toneDuration = 100*(1 + [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey]);
    trial.toneIntensity = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneIntensityKey];
    
    
    // Sum up all the repsRemaining (different from repsRemaining as it includes both valid and invalids)
    nToneRepsRemaining = 0;
    nToneRepsRemaining += pBS->toneRepsRemaining;
    
    nLaserRepsRemaining = 0;
    nLaserRepsRemaining += pBS->laserRepsRemaining;
    
    nToneLaserRepsRemaining = 0;
    nToneLaserRepsRemaining += pBS->toneLaserRepsRemaining;
    
    nTotalRepsRemaining = nToneRepsRemaining + nLaserRepsRemaining + nToneLaserRepsRemaining;
    
    // Next block?
    nTotalRepsThisBlock = blockStatus.noReps + blockStatus.noLaserReps + blockStatus.noToneLaserReps;
    
    if (nTotalRepsRemaining < 1) {
        if (pBS->repsDone >= nTotalRepsThisBlock) {
            pBS->blocksDone++;
        }
        blockStatus.toneRepsRemaining = blockStatus.noReps;
        blockStatus.laserRepsRemaining = blockStatus.noLaserReps;
        blockStatus.toneLaserRepsRemaining = blockStatus.noToneLaserReps;
        nToneRepsRemaining = pBS->toneRepsRemaining;
        nLaserRepsRemaining = pBS->laserRepsRemaining;
        nToneLaserRepsRemaining = pBS->toneLaserRepsRemaining;
        nTotalRepsRemaining = nTotalRepsThisBlock;
        pBS->repsDone = 0;
    }
    
    NSLog(@"Trial# =  %ld", (1 + pBS->repsDone));
    NSLog(@"Block# =  %ld", (1 + pBS->blocksDone));
    
    // Finished with all blocks?
    if (pBS->blocksDone >= pBS->blockLimit) {
        return NO;                                              // time to stop
    }
 
    // Choose next trial
    repChosen = (rand() % nTotalRepsRemaining) + 1;
    NSLog(@"repChosen:  %1ld", repChosen);
    if (repChosen <= blockStatus.toneRepsRemaining) {   // it's a tone trial
        trial.toneTrial = YES; trial.stimTrial = NO;
        //currentSum = pBS->toneLaserRepsRemaining;
         NSLog(@"Tone trial");
    }
    
    else if (repChosen <= nToneRepsRemaining + nLaserRepsRemaining) {
        trial.toneTrial = NO; trial.stimTrial = YES;
        //currentSum = pBS->nLaserRepsRemaining;
         NSLog(@"Laser trial");
    }
    
    else {
        trial.toneTrial = YES; trial.stimTrial = YES;
        //currentSum = pBS->nToneRepsRemaining;
         NSLog(@"Tone+Laser trial");
    }
    //NSLog(@"Tone trial:  %hhd", trial.toneTrial);
    //NSLog(@"Laser trial:  %hhd", trial.stimTrial);
    
    // Other parameters

    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:ARFRewardMSKey];
    
    // Set up laser stimulations
    float powerMW = (trial.stimTrial) ? [[NSUserDefaults standardUserDefaults] floatForKey:kARFLaserPowerMWKey] : 0.0;
    pTrain = [ARFUtilities opticalTrainParameters:powerMW];
    if (pTrain->amplitude == -FLT_MAX) {                // Invalid amplitude request -- stop running
        task.mode = kTaskIdle;
        return NO;
    }
    [stimTrainDevice setTrainParameters:pTrain];
    NSLog(@"LaserPowerMV: %f", pTrain->amplitude);
    NSLog(@"LaserPowerMW: %f", powerMW);
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr) pTrain];
    trial.laserPowerMW = powerMW;
    
    //pTrain = [ARFUtilities opticalTrainParameters:trial.stimTrial];
    //if (pTrain->amplitude == -FLT_MAX) {                // Invalid amplitude request -- stop running
    //    task.mode = kTaskIdle;
    //    return NO;
    //}
    //[stimTrainDevice setTrainParameters:pTrain];

    return YES;
}


@end
