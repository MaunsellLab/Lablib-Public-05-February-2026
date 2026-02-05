//
// ASTIntertrialState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTIntertrialState.h"
#import "ASTUtilities.h"

@implementation ASTIntertrialState

// Return an index for an active orientation that can be used on an instruction or decoy trial.  We can't use
// stim trials for this.

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
{
    long index, repOffsetChosen, nValid, nInvalid, currentSum, *pReps;
    
    nValid = nInvalid = 0;
    for (index = 0; index < pBS->numOri; index++) {         // count number of active orientations (including matches)
        nValid += pBS->validReps[index];
        nInvalid += pBS->invalidReps[index];
    }
    if (nValid + nInvalid == 0) {                           // no active non-match orientations
        return 0;
    }
    if ((validSide && (nValid == 0)) || (!validSide && (nInvalid  == 0))) {
        validSide = !validSide;                             // no active orientation on selected side; use other side
    }
    if (validSide) {
        pReps = pBS->validReps;
//        repOffsetChosen = (nValid < 2) ? 1 : (rand() % nValid);
        repOffsetChosen = (nValid < 1) ? 1 : (rand() % nValid);
    }
    else {
        pReps = pBS->invalidReps;
//        repOffsetChosen = (nInvalid < 2) ? 1 : (rand() % nInvalid);
        repOffsetChosen = (nInvalid < 1) ? 1 : (rand() % nInvalid);
    }
    for (index = currentSum = 0; index < pBS->numOri; index++) {
        if ((currentSum += pReps[index]) > repOffsetChosen) {
            break;
        }
    }
    return index;
}

- (void)dumpTrial;
{
    NSLog(@"\n attendLoc %ld\n", trial.attendLoc);
}

- (void)stateAction;
{
    long intertrialMS = task.behaveMonitor.intertrialMS;
    if (task.behaveMonitor.intertrialJitterPC > 0) {
        intertrialMS += rand() % lround((intertrialMS * task.behaveMonitor.intertrialJitterPC) / 100.0 + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    brokeDuringStim = NO;                           // flag for fixation break during stimulus presentation
    if ([self selectTrial]) {
        [task.stimuli makeStimuli:&trial];
        [task.dataController startDevices];
    }
    else {
        task.mode = kTaskIdle;                    // all blocks have been done
    }
}

- (NSString *)name;
{
    return @"ASTIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"ASTIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"ASTStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    long nStimValidRemaining, nStimInvalidRemaining;
    long nValidRemaining, nInvalidRemaining, sideIndex, repChosen, currentSum;
   
    // 0) update in case the user has changed any of the entries affecting block size
    [ASTUtilities updateBlockStatus];
    
    // 1) simply redo previous trial?
    if (trial.toBeRedone && ([task.defaults boolForKey:ASTRedoIncompValidMatchKey] ||
                            [task.defaults boolForKey:ASTRedoIncompInvalidMatchKey] ||
                            [task.defaults boolForKey:ASTRedoIncompValidNonmatchKey] ||
                            [task.defaults boolForKey:ASTRedoIncompInvalidNonmatchKey]))  {
        return YES;
    }

    // 2) count up all the repsRemaining this side (valid/invalids, stim/non-stim)
    nValidRemaining = nInvalidRemaining = nStimValidRemaining = nStimInvalidRemaining = 0;
    BlockStatus *pBS = task.pBS;
    for (long index = 0; index < pBS->numOri; index++) {
        nValidRemaining += pBS->validRepsRemaining[index];                           // base orientation
        nStimValidRemaining += pBS->validStimRepsRemaining[index];
        nInvalidRemaining += pBS->invalidRepsRemaining[index];
        nStimInvalidRemaining += pBS->invalidStimRepsRemaining[index];
    }
    long nRemaining = nValidRemaining + nInvalidRemaining + nStimValidRemaining + nStimInvalidRemaining;
    
    // 3) if we've finished this side repetition, advance to next rep, or next side or next separation
    if (nRemaining <= 0) {
        // decide whether it is time to switch to the other side
        if (--(pBS->sideRepsRemaining) <= 0) {
            if (--(pBS->sidesRemaining) <= 0) {
                if (--(pBS->rotationsRemaining) <= 0) {
                    pBS->sepsRemaining[trial.separationIndex] = NO;
                    long sepsRemaining = 0;
                    for (long sIndex = 0; sIndex < pBS->numSeparations; sIndex++) {
                        sepsRemaining += pBS->sepsRemaining[sIndex];
                    }
                    if (sepsRemaining <= 0) {
                        ++(pBS->blocksDone);
                        for (long sIndex = 0; sIndex < pBS->numSeparations; sIndex++) {
                            pBS->sepsRemaining[sIndex] = YES;
                        }
                        trial.separationIndex = rand() % pBS->numSeparations;
                    }
                    else {
                        trial.separationIndex = rand() % pBS->numSeparations;
                        while (!pBS->sepsRemaining[trial.separationIndex]) {
                            trial.separationIndex = (trial.separationIndex + 1) % pBS->numSeparations;
                        }
                    }
                    trial.separationDeg = pBS->separationsDeg[trial.separationIndex];
                    pBS->rotationsRemaining = kRotTypes;
                }
                trial.rotationType = 1 - trial.rotationType;        // switch to other rotation
                pBS->sidesRemaining = kLocations;
            }
            trial.attendLoc = 1 - trial.attendLoc;                  // switch to other side
            pBS->sideRepsRemaining = task.pBS->numSideReps;     // reset the sideRep counter
            pBS->validInstructDone = pBS->invalidInstructDone = pBS->validDecoyDone = pBS->invalidDecoyDone = 0;
        }
        [ASTUtilities updateBlockStatus];       // On side change for effort conditions, blockstatus is updated
        nValidRemaining = nInvalidRemaining = nStimValidRemaining = nStimInvalidRemaining = 0;
        for (long index = 0; index < pBS->numOri; index++) {               // reset validRepsRemaining
            pBS->validRepsRemaining[index] = pBS->validReps[index];
            pBS->validStimRepsRemaining[index] = pBS->validStimReps[index];
            pBS->invalidRepsRemaining[index] = pBS->invalidReps[index];
            pBS->invalidStimRepsRemaining[index] = pBS->invalidStimReps[index];
            nValidRemaining += pBS->validReps[index];
            nStimValidRemaining += pBS->validStimReps[index];
            nInvalidRemaining +=  pBS->invalidReps[index];
            nStimInvalidRemaining +=  pBS->invalidStimReps[index];
        }
        nRemaining = nValidRemaining + nInvalidRemaining + nStimValidRemaining + nStimInvalidRemaining;
   }
    if (pBS->blocksDone >= pBS->blockLimit) {                   // finished with all blocks?
        return NO;                                              // time to stop
    }
    
    // 4) set whether the trial is an instruction or decoy trial
    long testOriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    trial.stimTrial = NO;
    if ((trial.instructTrial = (pBS->validInstructDone < pBS->validInstructTrials))) { // valids done before invalids
        trial.validTrial = YES;
    }
    else if ((trial.instructTrial = (pBS->invalidInstructDone < pBS->invalidInstructTrials))) {
        trial.validTrial = NO;
    }
    else if ((trial.decoyTrial = (pBS->validDecoyDone < pBS->validDecoyTrials)))  {
        trial.validTrial = YES;
    }
    else if ((trial.decoyTrial = (pBS->invalidDecoyDone < pBS->invalidDecoyTrials)))  {
        trial.validTrial = NO;
    }

    // 5) if neither instructTrial nor decoyTrial, determine whether repChosen is valid or invalid,
    // whether it is a stim or non-stim, and whether it is a match or change
    else if (!trial.instructTrial && !trial.decoyTrial) {
        repChosen = (rand() % MAX(nRemaining, 1)) + 1;  // rand() % x chooses among {0, 1, 2..., x-1}
        if (repChosen <= nValidRemaining) {             // it is a valid trial
            trial.validTrial = YES;
            for (long tIndex = currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                currentSum += pBS->validRepsRemaining[tIndex];
                if (currentSum >= repChosen) {
                    testOriIndex = tIndex;
                    break;
                }
            }
        }
        else if (repChosen <= nValidRemaining + nStimValidRemaining) {
            repChosen -= nValidRemaining;
            trial.validTrial = trial.stimTrial = YES;
            for (long tIndex = currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                currentSum += pBS->validStimRepsRemaining[tIndex];
                if (currentSum >= repChosen) {
                    testOriIndex = tIndex;
                    break;
                }
            }
        }
        else if (repChosen <= nValidRemaining + nStimValidRemaining + nInvalidRemaining) {
            repChosen -= nValidRemaining + nStimValidRemaining;
            trial.validTrial = NO;
            for (long tIndex = currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                currentSum += pBS->invalidRepsRemaining[tIndex];
                if (currentSum >= repChosen) {
                    testOriIndex = tIndex;
                    break;
                }
            }
        }
        else {
            repChosen -= nValidRemaining + nStimValidRemaining + nInvalidRemaining;
            trial.validTrial = NO;
            trial.stimTrial = YES;
            for (long tIndex = currentSum = 0; tIndex < pBS->numOri; tIndex++) {
                currentSum += pBS->invalidStimRepsRemaining[tIndex];
                if (currentSum >= repChosen) {
                    testOriIndex = tIndex;
                    break;
                }
            }
        }
    }
    trial.laserPowerMW = (trial.stimTrial) ? [task.defaults floatForKey:kASTLaserPowerMWKey] : 0.0;
//    NSLog(@"AST: trial.stimTrial %d, trial.laserPowerMW %.3f", trial.stimTrial, trial.laserPowerMW);

    // 6) trialSide sets up the appropriate sequence of stimulus for the correctLoc (the tested location)
    // and randomly select it for the other
 
    trial.nonTargetTrial = (testOriIndex == 0);      // if test has 0° change, this is a match trial
    trial.attendLoc = attendLoc;
    trial.correctLoc = (trial.validTrial) ? attendLoc : 1 - attendLoc;
//    NSLog(@"SelectTrial: sampleIndex %ld; testIndex %ld", sampleOriIndex, testOriIndex);
//    NSLog(@"%@ trial; %@; Valid Loc %ld", trial.validTrial ? @"Valid" : @"Invalid",
//          trial.nonTargetTrial ? @"Match" : @"Nonmatch", trial.attendLoc);
//    NSLog(@"OriIndices:");
//    if ((trial.validTrial && testOriIndex == 2) || (!trial.validTrial && testOriIndex == 1)) {
//        NSLog(@"Trouble");
//    }
    //baseOriDeg = (sampleOriIndex == 0) ? 0.0 : 90.0;
    float baseOriDeg = 0.0;
    for (sideIndex = 0; sideIndex < kLocations; sideIndex++) {
        TrialSide *pSide = &trial.trialSide[sideIndex];                        // get a pointer to the trial side structure
        if (sideIndex == trial.attendLoc) {                         // attended location
            if (trial.validTrial) {                                 // attended side on valid trial
                pSide->oriIndices[kSampleStim] = 0;
                pSide->oriIndices[kTestStim] = testOriIndex;
                pSide->oriDegs[kSampleStim] = baseOriDeg;
                pSide->oriDegs[kTestStim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTestStim]] + baseOriDeg, 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTestStim] - pSide->oriDegs[kSampleStim];
            }
            else {                                                  // invalid on attended side, set random sample
                pSide->oriIndices[kSampleStim] = 1;     // tests won't appear on invalid
                pSide->oriDegs[kSampleStim] = 0.0;
                pSide->oriIndices[kTestStim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTestStim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
        }
        else {                                                      // unattended side
            if (trial.validTrial) {                                 // valid trial, random sample
                pSide->oriIndices[kSampleStim] = 1;                 // tests won't appear on valid side during invalid
                pSide->oriDegs[kSampleStim] = 0.0;
                pSide->oriIndices[kTestStim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTestStim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
            else {                                                  // invalid trial, set things up
                pSide->oriIndices[kSampleStim] = 0;
                pSide->oriIndices[kTestStim] = testOriIndex;
                pSide->oriDegs[kSampleStim] = 0.0;
                pSide->oriDegs[kTestStim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTestStim]] +
                                                   pSide->oriDegs[kSampleStim], 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTestStim] - pSide->oriDegs[kSampleStim];
            }
        }
//       NSLog(@"  %@ %ld %ld", sideIndex == trial.attendLoc ? @"Valid:  " : @"Invalid:",
//            pSide->oriIndices[kSampleStim], pSide->oriIndices[kTestStim]);
    }
    return YES;
}

@end
