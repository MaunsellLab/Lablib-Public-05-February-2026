//
//  SDRIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRIntertrialState.h"
#import "SDRUtilities.h"


@implementation SDRIntertrialState

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
{
    long index, aIndex, repChosen, nValid, nInvalid, currentSum, *pReps;
    
    nValid = nInvalid = 0;
    for (index = 0; index < pBS->numOri; index++) {         // count number of active, orientations (including matches)
        nValid += pBS->validReps[index];
        nInvalid += pBS->invalidReps[index];
    }
    if (nValid + nInvalid == 0) {                           // no active orientations
        return 0;
    }
    if ((validSide && (nValid == 0)) || (!validSide && (nInvalid == 0))) {
        validSide = !validSide;                              // no active orientation on selected side; use other side
    }
    if (validSide) {
        repChosen = (nValid < 2) ? 1 : (rand() % nValid);
        pReps = pBS->validReps;
    }
    else {
        repChosen = (nInvalid < 2) ? 1 : (rand() % nInvalid);
        pReps = pBS->invalidReps;
    }
    for (aIndex = currentSum = 0; aIndex < pBS->numOri; aIndex++) {
        if ((currentSum += pReps[aIndex]) > repChosen) {
            break;
        }
    }
    return aIndex;
}

- (void)dumpTrial;
{
	NSLog(@"\n attendLoc %ld\n", trial.attendLoc);
}

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;
    
    intertrialMS = [[task defaults] integerForKey:SDRIntertrialMSKey];
    intertrialJitterPC = [[task defaults] integerForKey:SDRIntertrialJitterPCKey];
    if (intertrialJitterPC > 0)
    {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS+1);
    }
	expireTime = [LLSystemUtil timeFromNow:intertrialMS];
	eotCode = kEOTCorrect;							// default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	
	if (![self selectTrial]) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
	[[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
//	[self dumpTrial];
	[stimuli makeStimuli:&trial];
}

- (NSString *)name;
{
    return @"SDRIntertrial";
}

- (LLState *)nextState;
{
    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"SDREndtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"SDRStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.

- (BOOL)selectTrial;
{
    long index, sIndex, tIndex, nRemaining, nValidRemaining, nInvalidRemaining, sideIndex, repChosen, currentSum;
    long sampleOriIndex, test1OriIndex, nValid, nInvalid;
    bool breakOuterLoop;
    float baseOriDeg;
    TrialSide *pSide;
	BlockStatus *pBS = &blockStatus;
   
    // 0) check that the user hasn't changed any of the entries affecting block size
    
    [SDRUtilities updateBlockStatus];
    
    // 1) redo previous trial?
    
       // if (trial.toBeRedone && [[task defaults] boolForKey:SDRRedoIncompMatchKey]) {
       // return YES;
    
    if (trial.toBeRedone && [[task defaults] boolForKey:SDRRedoIncompValidMatchKey]) {
        return YES;
    }
    if (trial.toBeRedone && [[task defaults] boolForKey:SDRRedoIncompInvalidMatchKey]) {
            return YES;
    }
    if (trial.toBeRedone && [[task defaults] boolForKey:SDRRedoIncompValidNonmatchKey]) {
            return YES;
    }
    if (trial.toBeRedone && [[task defaults] boolForKey:SDRRedoIncompInvalidNonmatchKey]) {
            return YES;
    }
    
    // 2) sum up all the repsRemaining (includes both valid and invalids)
    
    nValid = nInvalid = nValidRemaining = nInvalidRemaining = 0;
    for (index = 0; index < pBS->numOri; index++) {
        nValid += pBS->validReps[index];
        nInvalid += pBS->invalidReps[index];
        nValidRemaining += pBS->validRepsRemaining[0][index];                           // base orientation
        nValidRemaining += pBS->validRepsRemaining[1][index];                           // base +90°
        nInvalidRemaining += pBS->invalidRepsRemaining[0][index];
        nInvalidRemaining += pBS->invalidRepsRemaining[1][index];
	}
    nRemaining = nValidRemaining + nInvalidRemaining;
    
    // 3) check whether all the trials for this side are complete; if so, move on

    if (nRemaining <= 0) {                                                              // finished with current side?
        //** Temporary ** SG
        if ([[task defaults] boolForKey:SDRDoSideKey]) {                                // whether to switch sides
		attendLoc = 1 - attendLoc;                                                      // move to the other side
        }
        for (index = nValidRemaining = 0; index < pBS->numOri; index++) {               // reset validRepsRemaining
            pBS->validRepsRemaining[0][index] = pBS->validReps[index];
            pBS->validRepsRemaining[1][index] = pBS->validReps[index];
            nValidRemaining += 2 * pBS->validReps[index];
            pBS->invalidRepsRemaining[0][index] = pBS->invalidReps[index];
            pBS->invalidRepsRemaining[1][index] = pBS->invalidReps[index];
            nInvalidRemaining +=  2 * pBS->invalidReps[index];
        }
        nRemaining = nValidRemaining + nInvalidRemaining;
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
    
    if ((trial.instructTrial = (pBS->validInstructDone < pBS->validInstructTrials))) { // valids done before invalids
        trial.validTrial = YES;
        trial.decoyTrial = NO;
        sampleOriIndex = rand() % 2;
        test1OriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.instructTrial = (pBS->invalidInstructDone < pBS->invalidInstructTrials))) {
        trial.validTrial = NO;
        trial.decoyTrial = NO;
        sampleOriIndex = rand() % 2;
        test1OriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.decoyTrial = (pBS->validDecoyDone < pBS->validDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = YES;
        sampleOriIndex = rand() % 2;
        test1OriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.decoyTrial = (pBS->invalidDecoyDone < pBS->invalidDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = NO;
        sampleOriIndex = rand() % 2;
        test1OriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    
    // 5) if neither instructTrial nor decoyTrial, determine whether repChosen is valid or invalid,
    // and whether it is a match or change
    
    else {
        repChosen = (rand() % nRemaining) + 1;          // rand() % x chooses among {0, 1, 2..., x-1}
        breakOuterLoop = NO;
        if (repChosen <= nValidRemaining) {             // it is a valid trial
            trial.validTrial = YES;
            for (sIndex = currentSum = 0; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->validRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        test1OriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
        else {                                          // it is an invalid trial
            trial.validTrial = NO;
            for (sIndex = 0, currentSum = nValidRemaining; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->invalidRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        test1OriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
    }
    
    // 6) trialSide sets up the appropriate sequence of stimulus for the correctLoc (the tested location)
    // and randomly select it for the other
 
    trial.matchTrial = (test1OriIndex == 0);      // if test1 has 0° change, this is a match trial
    trial.attendLoc = attendLoc;
    trial.correctLoc = (trial.validTrial) ? attendLoc : 1 - attendLoc;
    
    NSLog(@"SelectTrial:");
    NSLog(@"sampleIndex %ld; test1Index %ld", sampleOriIndex, test1OriIndex);
    NSLog(@"%@ trial; %@; Valid Loc %ld", trial.validTrial ? @"Valid" : @"Invalid",
          trial.matchTrial ? @"Match" : @"Nonmatch", trial.attendLoc);
    NSLog(@"OriIndices:");
    if ((trial.validTrial && test1OriIndex == 2) || (!trial.validTrial && test1OriIndex == 1)) {
        NSLog(@"Trouble");
    }
    baseOriDeg = (sampleOriIndex == 0) ? 0.0 : 90.0;
    for (sideIndex = 0; sideIndex < kLocations; sideIndex++) {
        pSide = &trial.trialSide[sideIndex];                        // get a pointer to the trial side structure
        if (sideIndex == trial.attendLoc) {                         // attended location
            if (trial.validTrial) {                                 // attended side on valid trial
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = test1OriIndex;
                if (trial.matchTrial) {                             // second test changes on match trial
                    index = (nValid / 2 < 2) ? 1 : (rand() % (nValid / 2));
                    for (tIndex = 1, currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                        currentSum += pBS->validReps[tIndex];
                        if (currentSum >= index) {
                            pSide->oriIndices[kTest2Stim] = tIndex;
                            break;
                        }
                    }
                }
                pSide->oriDegs[kSampleStim] = baseOriDeg;
                pSide->oriDegs[kTest1Stim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTest1Stim]] + baseOriDeg, 360);
                pSide->oriDegs[kTest2Stim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTest2Stim]] + baseOriDeg, 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTest2Stim] - pSide->oriDegs[kSampleStim];
            }
            else {                                                  // invalid on attended side, set random sample
                pSide->oriIndices[kSampleStim] = (rand() % 2);      // tests won't appear on invalid
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTest1Stim] = pSide->oriDegs[kTest2Stim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
        }
        else {                                                      // unattended side
            if (trial.validTrial) {                                 // valid trial, random sample
                pSide->oriIndices[kSampleStim] = (rand() % 2);      // tests won't appear on valid side during invalid
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTest1Stim] = pSide->oriDegs[kTest2Stim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
            else {                                                  // invalid trial, set things up
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTest1Stim] = pSide->oriIndices[kTest2Stim] = test1OriIndex;
                if (trial.matchTrial) {                             // if match trial, the second test needs to change
                    index = (nInvalid / 2 < 2) ? 1 : (rand() % (nInvalid / 2));
                    for (tIndex = 1, currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                        currentSum += pBS->invalidReps[tIndex];
                        if (currentSum >= index) {
                            pSide->oriIndices[kTest2Stim] = tIndex;
                            break;
                        }
                    }
                }
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriDegs[kTest1Stim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTest1Stim]] +
                                                   pSide->oriDegs[kSampleStim], 360);
                pSide->oriDegs[kTest2Stim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTest2Stim]] +
                                                   pSide->oriDegs[kSampleStim], 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTest2Stim] - pSide->oriDegs[kSampleStim];
            }
        }
       NSLog(@"  %@ %ld %ld %ld", sideIndex == trial.attendLoc ? @"Valid:  " : @"Invalid:",
             pSide->oriIndices[kSampleStim], pSide->oriIndices[kTest1Stim], pSide->oriIndices[kTest2Stim]);
    }
    return YES;
}

@end
