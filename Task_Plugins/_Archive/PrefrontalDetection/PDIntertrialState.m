//
//  PDIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDIntertrialState.h"
#import "PDUtilities.h"


@implementation PDIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n attendLoc %ld\n", trial.attendLoc);
}

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;
    
    intertrialMS = [[task defaults] integerForKey:PDIntertrialMSKey];
    intertrialJitterPC = [[task defaults] integerForKey:PDIntertrialJitterPCKey];
    if (intertrialJitterPC > 0)
    {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS+1);
    }
	expireTime = [LLSystemUtil timeFromNow:intertrialMS];
	eotCode = kEOTCorrect;							// default eot code is correct
    incompleteCode = -1;                // default is not an incomplete trial
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation
    isSaccadeEarly = NO;
    isSaccadeTooFast = NO;
    isSaccadeWrong = NO;
    
	if (![self selectTrial]) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
	[[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
//	[self dumpTrial];
	[stimuli makeStimuli:&trial];
//	[stimuli dumpStimList];
    [[task dataController] startDevice];                // *** New from Bram's code V4CAN
}

- (NSString *)name {

    return @"PDIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"PDEndtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"PDStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long startIndex, endIndex, repsRemaining, nValidRemaining, nInvalidRemaining, sideIndex, repChosen, currentSum, sampleOriIndex, test1OriIndex;
    bool breakOuterLoop;
    float invalidOriDeg[2];
    TrialSide *pSide;
	BlockStatus *pBS = &blockStatus;
    
    // 0) check that the user hasn't changed any of the entries affecting block size
    
    [PDUtilities updateBlockStatus];
    
    // 1) redo previous trial?
    trial.redoingError = redoError;
    trial.redoingIncomplete = redoIncomplete;
    if (trial.redoingIncomplete || trial.redoingError) {
        return YES;
    }
    // 2) sum up all the repsRemaining (different from repsRemaining as it includes both valid and invalids)
    
    repsRemaining = 0;
    nValidRemaining = 0;
    nInvalidRemaining = 0;
    
    // 2a) sum the reps in validRepsRemaining
    for (startIndex = 0; startIndex < pBS->numOri; startIndex++) {
        for (endIndex = 0; endIndex < pBS->numOri; endIndex++) {
            nValidRemaining += pBS->validRepsRemaining[startIndex][endIndex];
            repsRemaining += pBS->validRepsRemaining[startIndex][endIndex];
        }
	}
    // 2b) sum the reps in validRepsRemaining
    for (startIndex = 0; startIndex < 2; startIndex++) {
        for (endIndex = 0; endIndex < 2; endIndex++) {
            nInvalidRemaining += pBS->invalidRepsRemaining[startIndex][endIndex];
            repsRemaining += pBS->invalidRepsRemaining[startIndex][endIndex];
        }
	}
    
    // 3) check whether all the trials for that side are complete; if so, move on
    if (repsRemaining <= 0) {                                                           // finished with one side?
		attendLoc = 1 - attendLoc;                                                      // move to the other side
        for (startIndex = repsRemaining = 0; startIndex < pBS->numOri; startIndex++) {  // reset validRepsRemaining
            for (endIndex = 0; endIndex < pBS->numOri; endIndex++) {
                pBS->validRepsRemaining[startIndex][endIndex] = pBS->validReps;
                if (startIndex == endIndex) {
                    pBS->validRepsRemaining[startIndex][endIndex] *= pBS->numOri - 1;
                }
                nValidRemaining += pBS->validRepsRemaining[startIndex][endIndex];
                repsRemaining += pBS->validRepsRemaining[startIndex][endIndex];
            }
        }
        for (startIndex = 0; startIndex < 2; startIndex++) {                           // reset invalidRepsRemaining
            for (endIndex = 0; endIndex < 2; endIndex++) {
                pBS->invalidRepsRemaining[startIndex][endIndex] = pBS->invalidReps;
                nInvalidRemaining += pBS->invalidRepsRemaining[startIndex][endIndex];
                repsRemaining += pBS->invalidRepsRemaining[startIndex][endIndex];
            }
        }
        pBS->validInstructDone = pBS->invalidInstructDone = pBS->validDecoyDone = pBS->invalidDecoyDone = 0;
		if (++(pBS->sidesDone) >= kLocations) {                 // finished with both sides?
			pBS->blocksDone++;                                  // move to the next block
			pBS->sidesDone = 0;                                 // clear the number of sides done
		}
	}
	if (pBS->blocksDone >= pBS->blockLimit) {                   // finished with all blocks?
		return NO;                                              // time to stop
	}
    
    // 4) set whether the trial is an instruction or decoy trial
    if ((trial.instructTrial = (pBS->validInstructDone < pBS->validInstructTrials))) {
        trial.decoyTrial = NO;
        trial.validTrial = YES;
        sampleOriIndex = rand() % pBS->numOri;
        test1OriIndex = rand() % pBS->numOri;
    }
    else if ((trial.instructTrial = (pBS->invalidInstructDone < pBS->invalidInstructTrials))) {
        trial.decoyTrial = NO;
        trial.validTrial = NO;
        sampleOriIndex = rand() % 2;
        test1OriIndex = rand() % 2;
    }
    else if ((trial.decoyTrial = (pBS->validDecoyDone < pBS->validDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = YES;
        sampleOriIndex = rand() % pBS->numOri;
        test1OriIndex = rand() % pBS->numOri;
    }
    else if ((trial.decoyTrial = (pBS->invalidDecoyDone < pBS->invalidDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = NO;
        sampleOriIndex = rand() % 2;
        test1OriIndex = rand() % 2;
    }
    
    // 5) if neither instructTrial nor decoyTrial, determine whether repChosen is valid or invalid, and whether it is a match or change
    else {
        repChosen = (rand() % repsRemaining) + 1; // rand() % x chooses among {0, 1, 2..., x-1}
        breakOuterLoop = NO;
        if (repChosen <= nValidRemaining) {     // it is a valid trial
            trial.validTrial = YES;
            currentSum = 0;
            for (startIndex = 0; startIndex < pBS->numOri && !breakOuterLoop; startIndex++) {
                for (endIndex = 0; endIndex < pBS->numOri; endIndex++) {
                    currentSum += pBS->validRepsRemaining[startIndex][endIndex]; // critical
                    if (currentSum >= repChosen) {
                        sampleOriIndex = startIndex;
                        test1OriIndex = endIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
        else {    // it is an invalid trial
            trial.validTrial = NO;
            currentSum = nValidRemaining;                               // start with an offset of nValidRemaining
            for (startIndex = 0; startIndex < 2 && !breakOuterLoop; startIndex++) {
                for (endIndex = 0; endIndex < 2; endIndex++) {
                    currentSum += pBS->invalidRepsRemaining[startIndex][endIndex];    // critical
                    if (currentSum >= repChosen) {
                        sampleOriIndex = startIndex;
                        test1OriIndex = endIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
    }
    
    //  6) trialSide sets up the appropriate sequence of stimulus for the correctLoc (the tested location), and randomly select it for the other
    invalidOriDeg[0] = 0;
    invalidOriDeg[1] = [[task defaults] floatForKey:PDInvalidChangeDegKey];
    
    trial.attendLoc = attendLoc;
    trial.correctLoc = (trial.validTrial) ? attendLoc : 1 - attendLoc;
    
    for (sideIndex = 0; sideIndex < kLocations; sideIndex++) {
        
        pSide = &trial.trialSide[sideIndex];    // get a pointer to the trial side
        
        if (sideIndex == trial.attendLoc) {     // attended location
            if (trial.validTrial) {
                
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = test1OriIndex;
                if (sampleOriIndex == test1OriIndex) {                   // If match trial, the second test needs to change
                    trial.matchTrial = YES;
                    do {
                        pSide->oriIndices[kTest2Stim] = (rand() % pBS->numOri);
                    } while (pSide->oriIndices[kTest2Stim] == pSide->oriIndices[kTest1Stim]);
                }
                else {
                    trial.matchTrial = NO;
                }
                pSide->oriDegs[kSampleStim] = pBS->orientationsDeg[pSide->oriIndices[kSampleStim]];
                pSide->oriDegs[kTest1Stim] = pBS->orientationsDeg[pSide->oriIndices[kTest1Stim]];
                pSide->oriDegs[kTest2Stim] = pBS->orientationsDeg[pSide->oriIndices[kTest2Stim]];
                pSide->oriChangeDeg = pSide->oriDegs[kTest2Stim] - pSide->oriDegs[kSampleStim];
            }
            else {      // if an invalid, the attended location has a random sample, and test1 and test2 are left as they are previously (bug?)
                // the best scenario would be leaving it as undefined, but I don't how to do that
                pSide->oriIndices[kSampleStim] = (rand() % pBS->numOri);
                pSide->oriDegs[kSampleStim] = pBS->orientationsDeg[pSide->oriIndices[kSampleStim]];
            }
        }
        else {                                  // unattended location
            if (trial.validTrial) {
                pSide->oriIndices[kSampleStim] = rand() % 2;
                pSide->oriDegs[kSampleStim] = invalidOriDeg[pSide->oriIndices[kSampleStim]];
            }
            else {
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = test1OriIndex;
                if (sampleOriIndex == test1OriIndex) {  // If match trial, the second test needs to change
                    trial.matchTrial = YES;
                    if (test1OriIndex == 0) {
                        pSide->oriIndices[kTest2Stim] = 1;
                    }
                    else {
                        pSide->oriIndices[kTest2Stim] = 0;
                    }
                }
                else {
                    trial.matchTrial = NO;
                }
                pSide->oriDegs[kSampleStim] = invalidOriDeg[pSide->oriIndices[kSampleStim]];
                pSide->oriDegs[kTest1Stim] = invalidOriDeg[pSide->oriIndices[kTest1Stim]];
                pSide->oriDegs[kTest2Stim] = invalidOriDeg[pSide->oriIndices[kTest2Stim]];
                pSide->oriChangeDeg = pSide->oriDegs[kTest2Stim] - pSide->oriDegs[kSampleStim];
            }
        }
    }
    
    // 7) reward
    if (trial.validTrial) {
        trial.rewardMS = [[task defaults] integerForKey:((trial.matchTrial) ?
                                                         PDRewardValidCRMSKey : PDRewardValidHitMSKey)];
    }
    else {
        trial.rewardMS = [[task defaults] integerForKey:((trial.matchTrial) ?
                                                         PDRewardInvalidCRMSKey : PDRewardInvalidHitMSKey)];
    }
    if (trial.correctLoc == 0) {
        trial.rewardMS += round(trial.rewardMS*[[task defaults] integerForKey:PDLeftRewardPCKey]/100);
    }
    
    // 8) Saccade goal
    trial.goalAlpha = [[task defaults] floatForKey:PDGoalAlphaKey];
    trial.goalTracksCorrectloc = [[task defaults] boolForKey:PDTrackCorrectLocKey];
    
    if (trial.goalAlpha == 0 || trial.goalTracksCorrectloc) {
        trial.goalLoc = -1; // The goal is either not appearing or tracks the correctLoc (tested location)
    }
    else {
        trial.goalLoc = (rand() % 2);
    }
    
    // 9) Are we counting a miss to test2 as a CR?
    if ([[task defaults] boolForKey:PDCountMissedTest2Key]) {
        trial.countMissedTest2 = YES;
    }
    else {
        trial.countMissedTest2 = NO;
    }
    
    return YES;
}

@end
