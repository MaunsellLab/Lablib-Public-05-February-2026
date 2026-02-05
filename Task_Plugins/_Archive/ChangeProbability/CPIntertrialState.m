//
//  CPIntertrialState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPIntertrialState.h"
#import "CPUtilities.h"

@implementation CPIntertrialState

- (void)dumpTrial;
{
    NSLog(@"Relevant side: %ld, Probe Side: %ld, Left Change %f, Right Change %f",
          trial.relevantSide, trial.probeSide, trial.sideChangeDeg[kLeftLoc], trial.sideChangeDeg[kRightLoc]);
}

- (void)stateAction;
{
    TrialDesc *pTS = &trial;
    
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPIntertrialMSKey]];
	eotCode = extendedEotCode = kEOTCorrect;		// default eot code is correct
    trial.trialCount = trialCount++;
    
	if (![self selectTrial]) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
    
	pTS->instructTrial = blockStatus.instructsDone < [[task defaults] floatForKey:CPNumInstructTrialsKey];
    pTS->currentState = blockStatus.currentState;              // load current state for trial
    pTS->relevantSide = pTS->currentState / 2;                  // load the relevant side
    if (!(blockStatus.currentState % 2)) {                     // high probability state
        pTS->changeProb = [[task defaults] floatForKey:CPChangeProbKey];
    }
    else {
        pTS->changeProb = 1.0 - [[task defaults] floatForKey:CPChangeProbKey];
    }
    
//	[self dumpTrial];
}

- (NSString *)name {

    return @"Intertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = extendedEotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"StartTrial"];
    }
    return nil;
}

- (BOOL)selectTrial;
{
    long index, changeIndex, probeIndex, nonprobeIndex;
    RepStatus *pR;
    BlockStatus *pBS = &blockStatus;
    
	[CPUtilities updateBlockStatus:&blockStatus];    // update the block and trial statuses
	if (blockStatus.blocksDone >= blockStatus.blockLimit) {             // finished all blocks?
		return NO;
	}
    pR = [CPUtilities repStatus:pBS];
    trial.relevantSide = blockStatus.currentState / kStimLocs;
    trial.sampleOrientation[kLeftLoc] = trial.testOrientation[kRightLoc] = 0.0;
//    trial.sideChangeDeg[kLeftLoc] = (rand() % 10000) < (trial.changeProb * 10000);
//    trial.sideChangeDeg[kRightLoc] = (rand() % 10000) < (trial.changeProb * 10000);

    // Decide whether it will be valid (probe on relevant side) or invalid.  
    
    if (trial.instructTrial || (pR->invalidRepsDone >= pR->invalidRepsNeeded) || (pR->invalidRepsNeeded == 0)) {
        trial.probeSide = trial.relevantSide;
    }
    else if (pR->validRepsDone >= pR->validRepsNeeded) {
        trial.probeSide = 1 - trial.relevantSide;
    }
    else if ((previousTrialInvalid || previousTrialInstruct) && (pR->validRepsDone < pR->validRepsNeeded)) {
        trial.probeSide = trial.relevantSide;
    }
    else {
        trial.probeSide = ((rand() % (pR->repsNeeded - pR->validRepsDone - pR->invalidRepsDone)) >
                            ((pR->invalidRepsNeeded - pR->invalidRepsDone) - 1))
                            ? trial.relevantSide : 1 - trial.relevantSide;
    }

    
//    trial.probeSide = ((rand() % 10000) < (trial.relevantProb * 10000)) ? trial.relevantSide : 1 - trial.relevantSide;
    
    // Check whether it's time to change sides or tasks
    
    // Instruction trial?
    
//    trial.instructTrial = (pBS->instructDone < pBS->instructTrials);
    trial.instructTrial = NO;
  
    // Decide which orientation change to do
    
    probeIndex = trial.probeSide;
    nonprobeIndex = 1 - trial.probeSide;
    if (trial.instructTrial) {                      // instruction trials maximally visible
        if (pBS->numChanges == 1) {
            index = 0;
        }
        else {
            index = (pBS->numChanges - 1) - (rand() % (pBS->numChanges  / 2));
        }
    }
    else {
        for (;;) {
            index = rand() % pBS->numChanges;
            if (probeIndex == trial.relevantSide) {
                if (pBS->validRepsDone[index] < pBS->validReps[index]) {
                    break;
                }
            }
            else {
                if (pBS->invalidRepsDone[index] < pBS->invalidReps[index]) {
                    break;
                }
            }
        }
    }
    trial.changeIndex = index;
    trial.sideChangeDeg[probeIndex] = ((rand() % 10000) < trial.changeProb * 10000) ?
                                            pBS->changes[trial.changeIndex] : 0.0;
    trial.testOrientation[probeIndex] = trial.sampleOrientation[probeIndex] + trial.sideChangeDeg[probeIndex];

    // For the unprobed side, the change probability is also trial.changeProb, and we pick an orientation change
    // at random from all possible changes weighted by their probabilities
    
    if ((rand() % 10000) >= trial.changeProb * 10000) {        // no change on this trial
        trial.sideChangeDeg[nonprobeIndex] = 0.0;
    }
    else {
        index = rand() % pR->repsNeeded;                        // each repetition equally likely; pick one
        for (changeIndex = 0; ; changeIndex++) {                             // find the change for our pick
            if (index - pBS->validReps[changeIndex] - pBS->invalidReps[changeIndex] < 0) {
                trial.sideChangeDeg[nonprobeIndex] = pBS->changes[changeIndex];
                break;
            }
            else {
                index -= pBS->validReps[changeIndex] + pBS->invalidReps[changeIndex];
            }
        }
    }
    trial.testOrientation[nonprobeIndex] = trial.sampleOrientation[nonprobeIndex] + trial.sideChangeDeg[nonprobeIndex];

    [[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
    
    return YES;
}

@end
