//
//  MSIntertrialState.m
//  Experiment
//
//  Copyright (c) 2019-2020. All rights reserved.
//

#import "MSIntertrialState.h"
#import "MSUtilities.h"


@implementation MSIntertrialState

- (void)stateAction;
{
    long intertrialMS; //, intertrialJitterPC, intertrialJitterMS;

    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSIntertrialMSKey];
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;                            // default eot code is correct
    incompleteCode = -1;                // default is not an incomplete trial
    isSaccadeEarly = NO;
    isSaccadeTooFast = NO;
    if (![self selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [task.dataDoc putEvent:@"blockStatus" withData:(void *)&blockStatus];
    [task.stimuli makeStimuli:&trial];
    [task.dataController startDevice];                // *** New from Bram's code V4CAN
}

- (NSString *)name {

    return @"MSIntertrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"MSEndtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MSStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    long memoryRepsRemaining, visualRepsRemaining, totalRepsRemaining, index,currentSum, repChosen, totalRepsThisBlock;
    long fixateMS, fixJitterMS, fixJitterPC, delayJitterPC, delayJitterMS, delayMS;

    BlockStatus *pBS = &blockStatus;
    
    // Check that the user hasn't changed any of the entries affecting block size
    [MSUtilities updateBlockStatus];
    
    // fixation
    fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSFixateMSKey];
    fixJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:MSFixJitterPCKey];
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += rand() % (fixJitterMS + 1);
    }
    trial.fixateMS = fixateMS;

    //delay
    delayMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSDelayMSKey];
    delayJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:MSDelayJitterPCKey];
    if (delayJitterPC > 0){
        delayJitterMS = round((delayMS * delayJitterPC) / 100.0);
        delayMS += rand() % (delayJitterMS + 1);
    }
    trial.delayMS = delayMS;
    
    // Redo previous trial?
    trial.redoingError = redoError;
    trial.redoingIncomplete = redoIncomplete;
    if (trial.redoingIncomplete || trial.redoingError) {
        return YES;
    }
    
    // Sum up all the repsRemaining (different from repsRemaining as it includes both valid and invalids)
    memoryRepsRemaining = 0;
    for (index = 0; index<pBS->numPositions; index++){
        memoryRepsRemaining += pBS->repsRemaining[index];
    }
    visualRepsRemaining = 0;
    for (index = 0; index<pBS->numPositions; index++){
        visualRepsRemaining += pBS->visualRepsRemaining[index];
    }
    totalRepsRemaining = memoryRepsRemaining + visualRepsRemaining;

    // Next block?
    totalRepsThisBlock = (blockStatus.repsPerPosition + blockStatus.visualRepsPerPosition) * blockStatus.numPositions;
    if (totalRepsRemaining < 1) {
        if (pBS->repsDone >= totalRepsThisBlock) {
            pBS->blocksDone++;
        }
        for (index = 0; index < blockStatus.numPositions; index++) {
            blockStatus.repsRemaining[index] = blockStatus.repsPerPosition;
            blockStatus.visualRepsRemaining[index] = blockStatus.visualRepsPerPosition;
        }
        totalRepsRemaining = totalRepsThisBlock;
        pBS->repsDone = 0;
    }
    
    // Finished with all blocks?
    if (pBS->blocksDone >= pBS->blockLimit) {
        return NO;                                              // time to stop
    }
    
    // Choose next trial
    repChosen = (rand() % totalRepsRemaining) + 1;
    if (repChosen > visualRepsRemaining) {
        trial.visuallyGuided = NO;
        trial.delayAlpha = [[NSUserDefaults standardUserDefaults] floatForKey:MSDelayAlphaKey];
        currentSum = visualRepsRemaining;
        for (index=0; index<pBS->numPositions; index++) {
            currentSum += pBS->repsRemaining[index];
            if (currentSum >= repChosen) {
                trial.positionIndex = index;
                trial.polarDeg = pBS->polarDeg[index];
                trial.azimuthDeg = pBS->azimuthDeg[index];
                trial.elevationDeg = pBS->elevationDeg[index];
                break;
            }
        }
    }
    else {
        trial.visuallyGuided = YES;
        trial.delayAlpha = 1.0;
        currentSum = 0;
        for (index=0; index<pBS->numPositions; index++) {
            currentSum += pBS->visualRepsRemaining[index];
            if (currentSum >= repChosen) {
                trial.positionIndex = index;
                trial.polarDeg = pBS->polarDeg[index];
                trial.azimuthDeg = pBS->azimuthDeg[index];
                trial.elevationDeg = pBS->elevationDeg[index];
                break;
            }
        }
    }
    // Other parameters
    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSRewardMSKey];
    trial.goalDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSGoalMSKey];
    trial.tooFastMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSTooFastMSKey];
    trial.maxSaccadeDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSSaccadeTimeMSKey];
    trial.reactMS = [[NSUserDefaults standardUserDefaults] integerForKey:MSRespTimeMSKey];
    return YES;
}

@end
