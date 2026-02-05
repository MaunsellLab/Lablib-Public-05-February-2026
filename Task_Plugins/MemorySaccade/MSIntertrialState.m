//
// MSIntertrialState.m
//
// Copyright 2006-2024. All rights reserved.
//

#import "MSIntertrialState.h"
#import "MSUtilities.h"

@implementation MSIntertrialState

- (void)dumpTrial;
{
}

- (void)stateAction;
{
    long intertrialMS; //, intertrialJitterPC, intertrialJitterMS;
    
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMSIntertrialMSKey];
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    incompleteCode = -1;                // default is not an incomplete trial

    if (![self selectTrial]) {
        msTask.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    [msTask.dataDoc putEvent:@"blockStatus" withData:(void *)msTask.pBS];
    [msTask.stimuli makeStimuli];
    [msTask.dataController startDevices];                // *** New from Bram's code V4CAN
}

- (NSString *)name {

    return @"MSIntertrial";
}

- (LLState *)nextState {

    if (msTask.mode == kTaskIdle) {
        return [msTask.stateSystem stateNamed:@"MSEndtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [msTask.stateSystem stateNamed:@"MSStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    long memoryRepsRemaining, visualRepsRemaining, totalRepsRemaining, index,currentSum, repChosen, totalRepsThisBlock, fixateMS, fixJitterMS, fixJitterPC, delayJitterPC, delayJitterMS, delayMS;

    BlockStatus *pBS = msTask.pBS;
    
    // Check that the user hasn't changed any of the entries affecting block size
    [MSUtilities updateBlockStatus];
    
    // fixation
    fixateMS = [msTask.defaults integerForKey:kMSFixateMSKey];
    fixJitterPC = [msTask.defaults integerForKey:kMSFixJitterPCKey];
    if (fixJitterPC > 0){
        fixJitterMS = round((fixateMS * fixJitterPC) / 100.0);
        fixateMS += rand() % (fixJitterMS + 1);
    }
    msTask.pT->fixateMS = fixateMS;

    //delay
    delayMS = [msTask.defaults integerForKey:kMSDelayMSKey];
    delayJitterPC = [msTask.defaults integerForKey:kMSDelayJitterPCKey];
    if (delayJitterPC > 0){
        delayJitterMS = round((delayMS * delayJitterPC) / 100.0);
        delayMS += rand() % (delayJitterMS + 1);
    }
    msTask.pT->delayMS = delayMS;
    
    // Redo previous trial?
    msTask.pT->redoingError = redoError;
    msTask.pT->redoingIncomplete = redoIncomplete;
    if (msTask.pT->redoingIncomplete || msTask.pT->redoingError) {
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
    totalRepsThisBlock = (msTask.pBS->repsPerPosition + msTask.pBS->visualRepsPerPosition) * msTask.pBS->numPositions;
    if (totalRepsRemaining < 1) {
        if (pBS->repsDone >= totalRepsThisBlock) {
            pBS->blocksDone++;
        }
        for (index = 0; index < msTask.pBS->numPositions; index++) {
            msTask.pBS->repsRemaining[index] = msTask.pBS->repsPerPosition;
            msTask.pBS->visualRepsRemaining[index] = msTask.pBS->visualRepsPerPosition;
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
        msTask.pT->visuallyGuided = NO;
        currentSum = visualRepsRemaining;
        for (index=0; index<pBS->numPositions; index++) {
            currentSum += pBS->repsRemaining[index];
            if (currentSum >= repChosen) {
                msTask.pT->positionIndex = index;
                msTask.pT->polarDeg = pBS->polarDeg[index];
                msTask.pT->azimuthDeg = pBS->azimuthDeg[index];
                msTask.pT->elevationDeg = pBS->elevationDeg[index];
                break;
            }
        }
    }
    else {
        msTask.pT->visuallyGuided = YES;
        currentSum = 0;
        for (index=0; index<pBS->numPositions; index++) {
            currentSum += pBS->visualRepsRemaining[index];
            if (currentSum >= repChosen) {
                msTask.pT->positionIndex = index;
                msTask.pT->polarDeg = pBS->polarDeg[index];
                msTask.pT->azimuthDeg = pBS->azimuthDeg[index];
                msTask.pT->elevationDeg = pBS->elevationDeg[index];
                break;
            }
        }
    }
    // Other parameters
    msTask.pT->goalRemains = [msTask.defaults boolForKey:kMSGoalRemainsKey];
    if (msTask.pT->visuallyGuided) {
        msTask.pT->delayAlpha = 1;
    }
    else {
        msTask.pT->delayAlpha = msTask.pT->goalRemains ? [msTask.defaults floatForKey:kMSDelayAlphaKey] : 0;
    }
    msTask.pT->rewardMS = [msTask.defaults integerForKey:kMSRewardBaseKey];
    msTask.pT->goalDurMS = [msTask.defaults integerForKey:kMSGoalMSKey];
    msTask.pT->tooFastMS = [msTask.defaults integerForKey:kMSTooFastMSKey];
    msTask.pT->maxSaccadeDurMS = [msTask.defaults integerForKey:kMSSaccadeTimeMSKey];
    msTask.pT->reactMS = [msTask.defaults integerForKey:kMSReactMSKey];
    return YES;
}

@end
