//
// SDTIntertrialState.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTIntertrialState.h"
#import "SDTUtilities.h"

@implementation SDTIntertrialState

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
    NSLog(@"activeOriIndex: %ld", index);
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
    return @"SDTIntertrial";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SDTIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"SDTStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    long index, oIndex, sIndex, tIndex, nRemaining, nStimValidRemaining, nStimInvalidRemaining;
    long nValidRemaining, nInvalidRemaining, sideIndex, repChosen, currentSum;
    long sampleOriIndex, testOriIndex;
    bool breakOuterLoop;
    float baseOriDeg;
    TrialSide *pSide;
    BlockStatus *pBS = &IDBlockStatus;
   
    // 0) update in case the user hasn't changed any of the entries affecting block size
    [SDTUtilities updateBlockStatus];
    
    // 1) redo previous trial?
    if (trial.toBeRedone &&
        ([task.defaults boolForKey:kSDTRedoIncompValidMatchKey] ||
        [task.defaults boolForKey:kSDTRedoIncompInvalidMatchKey] ||
        [task.defaults boolForKey:kSDTRedoIncompValidNonmatchKey] ||
        [task.defaults boolForKey:kSDTRedoIncompInvalidNonmatchKey]))  {
        return YES;
    }

    // 2) count up all the repsRemaining (includes both valid and invalids, stim and non-stim)
    nValidRemaining = nInvalidRemaining = 0;
    nStimValidRemaining = nStimInvalidRemaining = 0;
    for (index = 0; index < pBS->numOri; index++) {
//        for (oIndex = 0; oIndex < 2; oIndex++) {
            for (oIndex = 0; oIndex < 1; oIndex++) {
            nValidRemaining += pBS->validRepsRemaining[oIndex][index];                           // base orientation
            nStimValidRemaining += pBS->validStimRepsRemaining[oIndex][index];
            nInvalidRemaining += pBS->invalidRepsRemaining[oIndex][index];
            nStimInvalidRemaining += pBS->invalidStimRepsRemaining[oIndex][index];
        }
    }
    nRemaining = nValidRemaining + nInvalidRemaining + nStimValidRemaining + nStimInvalidRemaining;
    
    // 3) check whether all the trials for this side are complete; if so, do the other side
    long nRemainingSB;
    for (sIndex = nRemainingSB = 0; sIndex < pBS->numOri; sIndex++) {
//        for (oIndex = 0; oIndex < 2; oIndex++) {
        for (oIndex = 0; oIndex < 1; oIndex++) {
            nRemainingSB += pBS->validRepsRemaining[oIndex][sIndex];
            nRemainingSB += pBS->validStimRepsRemaining[oIndex][sIndex];
            nRemainingSB += pBS->invalidRepsRemaining[oIndex][sIndex];
            nRemainingSB += pBS->invalidStimRepsRemaining[oIndex][sIndex];
        }
    }
    long doneTrialsInSuperBlockSB = (pBS->blocksDoneSB * pBS->repsPerSide) + (pBS->repsPerSide -  nRemainingSB);
    
    if (nRemaining <= 0) {                                                              // finished with current side?
        long superBlockLimit = [task.defaults integerForKey:kSDTSuperBlockLimitKey];
        long superBlockLimitPC = [task.defaults integerForKey:kSDTSuperBlockLimitPCKey];
        if (superBlockLimitPC > 0 ){
            long superBlockLimitJitter = round((superBlockLimit * superBlockLimitPC) / 100.0);
            superBlockLimit += rand() % (superBlockLimitJitter + 1);
            NSLog(@"superBlockLimit %ld", superBlockLimit);
        }
        if ([task.defaults boolForKey:kSDTDoSideKey]& (doneTrialsInSuperBlockSB >= superBlockLimit)) {          // whether to switch sides
            attendLoc = 1 - attendLoc;                                                  // move to the other side
            pBS->superBlock++;                             // super block index
            pBS->validInstructDone = pBS->invalidInstructDone = pBS->validDecoyDone = pBS->invalidDecoyDone = 0;
        }
        [SDTUtilities updateBlockStatus];       // On side change for effort conditions, blockstatus is updated
        nValidRemaining = nInvalidRemaining = nStimValidRemaining = nStimInvalidRemaining = 0;
        for (index = 0; index < pBS->numOri; index++) {               // reset validRepsRemaining
//            for (oIndex = 0; oIndex < 2; oIndex++) {
                for (oIndex = 0; oIndex < 1; oIndex++) {
                pBS->validRepsRemaining[oIndex][index] = pBS->validReps[index];
                pBS->validStimRepsRemaining[oIndex][index] = pBS->validStimReps[index];
                pBS->invalidRepsRemaining[oIndex][index] = pBS->invalidReps[index];
                pBS->invalidStimRepsRemaining[oIndex][index] = pBS->invalidStimReps[index];
            }
//            nValidRemaining += 2 * pBS->validReps[index];
//            nStimValidRemaining += 2 * pBS->validStimReps[index];
//            nInvalidRemaining +=  2 * pBS->invalidReps[index];
//            nStimInvalidRemaining +=  2 * pBS->invalidStimReps[index];
            nValidRemaining += 1 * pBS->validReps[index];
            nStimValidRemaining += 1 * pBS->validStimReps[index];
            nInvalidRemaining +=  1 * pBS->invalidReps[index];
            nStimInvalidRemaining +=  1 * pBS->invalidStimReps[index];
        }
        nRemaining = nValidRemaining + nInvalidRemaining + nStimValidRemaining + nStimInvalidRemaining;
        //pBS->validInstructDone = pBS->invalidInstructDone = pBS->validDecoyDone = pBS->invalidDecoyDone = 0;
        pBS->blocksDoneSB++ ;
        if (++(pBS->sidesDone) >= kLocations) {                 // finished with both sides?
            pBS->blocksDone++;                                  // move to the next block
            pBS->sidesDone = 0;                                 // clear the number of sides done
        }
        if ([task.defaults boolForKey:kSDTDoSideKey] & (doneTrialsInSuperBlockSB >= superBlockLimit)) { // whether to switch sides
           pBS->blocksDoneSB = 0;
        }
    }
    if (pBS->blocksDone >= pBS->blockLimit) {                   // finished with all blocks?
        return NO;                                              // time to stop
    }
    
    // 4) set whether the trial is an instruction or decoy trial
    testOriIndex = sampleOriIndex = 0;
    trial.stimTrial = NO;
    if ((trial.instructTrial = (pBS->validInstructDone < pBS->validInstructTrials))) { // valids done before invalids
        trial.validTrial = YES;
        trial.decoyTrial = NO;
//        sampleOriIndex = rand() % 2;
        sampleOriIndex = 1;
        testOriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.instructTrial = (pBS->invalidInstructDone < pBS->invalidInstructTrials))) {
        trial.validTrial = NO;
        trial.decoyTrial = NO;
//        sampleOriIndex = rand() % 2;
        sampleOriIndex = 1;
        testOriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.decoyTrial = (pBS->validDecoyDone < pBS->validDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = YES;
//        sampleOriIndex = rand() % 2;
        sampleOriIndex = 1;
        testOriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }
    else if ((trial.decoyTrial = (pBS->invalidDecoyDone < pBS->invalidDecoyTrials)))  {
        trial.instructTrial = NO;
        trial.validTrial = NO;
//        sampleOriIndex = rand() % 2;
        sampleOriIndex = 1;
        testOriIndex = [self activeOriIndex:pBS validSide:trial.validTrial];
    }

    // 5) if neither instructTrial nor decoyTrial, determine whether repChosen is valid or invalid,
    // whether it is a stim or non-stim, and whether it is a match or change
    else {
        repChosen = (rand() % MAX(nRemaining, 1)) + 1;          // rand() % x chooses among {0, 1, 2..., x-1}
        breakOuterLoop = NO;
        if (repChosen <= nValidRemaining) {             // it is a valid trial
            trial.validTrial = YES;
            for (sIndex = currentSum = 0; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->validRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        testOriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
        else if (repChosen <= nValidRemaining + nStimValidRemaining) {
            repChosen -= nValidRemaining;
            trial.validTrial = trial.stimTrial = YES;
            for (sIndex = currentSum = 0; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->validStimRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        testOriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
        else if (repChosen <= nValidRemaining + nStimValidRemaining + nInvalidRemaining) {
            repChosen -= nValidRemaining + nStimValidRemaining;
            trial.validTrial = NO;
            for (sIndex = currentSum = 0; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->invalidRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        testOriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
        else {
            repChosen -= nValidRemaining + nStimValidRemaining + nInvalidRemaining;
            trial.validTrial = NO;
            trial.stimTrial = YES;
            for (sIndex = currentSum = 0; sIndex < 2 && !breakOuterLoop; sIndex++) {
                for (tIndex = 0; tIndex < pBS->numOri; tIndex++) {
                    currentSum += pBS->invalidStimRepsRemaining[sIndex][tIndex];
                    if (currentSum >= repChosen) {
                        sampleOriIndex = sIndex;
                        testOriIndex = tIndex;
                        breakOuterLoop = YES;
                        break;
                    }
                }
            }
        }
    }
    trial.laserPowerMW = (trial.stimTrial) ? [task.defaults floatForKey:kSDTLaserPowerMWKey] : 0.0;
    NSLog(@"SDT: trial.stimTrial %d, trial.laserPowerMW %.3f", trial.stimTrial, trial.laserPowerMW);
    trial.attentionType = [task.defaults integerForKey:kSDTAttentionTypeKey];

    // 6) trialSide sets up the appropriate sequence of stimulus for the correctLoc (the tested location)
    // and randomly select it for the other
 
    trial.nonTargetTrial = (testOriIndex == 0);      // if test has 0° change, this is a match trial
    trial.attendLoc = attendLoc;
    trial.correctLoc = (trial.validTrial) ? attendLoc : 1 - attendLoc;
    NSLog(@"SelectTrial: sampleIndex %ld; testIndex %ld", sampleOriIndex, testOriIndex);
    NSLog(@"%@ trial; %@; Valid Loc %ld", trial.validTrial ? @"Valid" : @"Invalid",
          trial.nonTargetTrial ? @"Match" : @"Nonmatch", trial.attendLoc);
    NSLog(@"OriIndices:");
    if ((trial.validTrial && testOriIndex == 2) || (!trial.validTrial && testOriIndex == 1)) {
        NSLog(@"Trouble");
    }
    //baseOriDeg = (sampleOriIndex == 0) ? 0.0 : 90.0;
    baseOriDeg = (sampleOriIndex == 0) ? 0.0:0.0;
    for (sideIndex = 0; sideIndex < kLocations; sideIndex++) {
        pSide = &trial.trialSide[sideIndex];                        // get a pointer to the trial side structure
        if (sideIndex == trial.attendLoc) {                         // attended location
            if (trial.validTrial) {                                 // attended side on valid trial
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTestStim] = testOriIndex;
                pSide->oriDegs[kSampleStim] = baseOriDeg;
                pSide->oriDegs[kTestStim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTestStim]] + baseOriDeg, 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTestStim] - pSide->oriDegs[kSampleStim];
            }
            else {                                                  // invalid on attended side, set random sample
//                pSide->oriIndices[kSampleStim] = (rand() % 2);      // tests won't appear on invalid
                pSide->oriIndices[kSampleStim] = 1;     // tests won't appear on invalid
//                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 0.0;
                pSide->oriIndices[kTestStim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTestStim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
        }
        else {                                                      // unattended side
            if (trial.validTrial) {                                 // valid trial, random sample
//                pSide->oriIndices[kSampleStim] = (rand() % 2);      // tests won't appear on valid side during invalid
                pSide->oriIndices[kSampleStim] = 1;      // tests won't appear on valid side during invalid
//              pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 0.0;
                  pSide->oriIndices[kTestStim] = pSide->oriIndices[kSampleStim];
                pSide->oriDegs[kTestStim] = pSide->oriDegs[kSampleStim];
                pSide->oriChangeDeg = 0;
            }
            else {                                                  // invalid trial, set things up
                pSide->oriIndices[kSampleStim] = sampleOriIndex;
                pSide->oriIndices[kTestStim] = testOriIndex;
//                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 90.0;
                pSide->oriDegs[kSampleStim] = (pSide->oriIndices[kSampleStim] == 0) ? 0.0 : 0.0;
                pSide->oriDegs[kTestStim] = fmodf(pBS->orientationsDeg[pSide->oriIndices[kTestStim]] +
                                                   pSide->oriDegs[kSampleStim], 360);
                pSide->oriChangeDeg = pSide->oriDegs[kTestStim] - pSide->oriDegs[kSampleStim];
            }
        }
       NSLog(@"  %@ %ld %ld", sideIndex == trial.attendLoc ? @"Valid:  " : @"Invalid:",
            pSide->oriIndices[kSampleStim], pSide->oriIndices[kTestStim]);
    }
    return YES;
}

@end
