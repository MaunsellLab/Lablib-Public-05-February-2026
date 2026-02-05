//
//  CRIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRIntertrialState.h"
#import "CRUtilities.h"

@implementation CRIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch attendLoc numStim targetIndex distIndex");
	NSLog(@"%d %ld %ld %ld\n", trial.catchTrial, trial.attendLoc, trial.numStim, trial.targetIndex);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRIntertrialMSKey]];
	eotCode = kMyEOTCorrect;							// default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	
	if (![self selectTrial]) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
	[[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
//	[self dumpTrial];
	[stimuli makeStimList:&trial];
//	[stimuli dumpStimList];
}

- (NSString *)name {

    return @"CRIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kMyEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"CRStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next. undone is an array twice as long as the number of changes, so it can
// register how many valid changes and how many invalid changes have yet to be done.

- (BOOL)selectTrial;
{
	long targetIndex, firstTargetIndex, maxTargetIndex, maxStimIndex, repSum, count, undone[kMaxOriChanges * 2];
	long index, repsDone, repsNeeded, validRepsNeeded, invalidRepsNeeded, *pUndone, stimProbTimes10000;
	long stimulusMS, interstimMS, reactMS, minTargetMS, maxTargetMS, meanTargetMS;
	float meanRateHz, lambda;
	BlockStatus *pBS = &blockStatus;

// First check that the user hasn't changed any of the entries affecting block size

	[CRUtilities updateBlockStatus];
	for (index = repsDone = validRepsNeeded = invalidRepsNeeded = 0; index < pBS->changes; index++) {
		validRepsNeeded += pBS->validReps[index];
		invalidRepsNeeded += pBS->invalidReps[index];
		repsDone += pBS->validRepsDone[index] + pBS->invalidRepsDone[index];
        undone[index] = pBS->validReps[index] - pBS->validRepsDone[index];
        undone[index + pBS->changes] = pBS->invalidReps[index] - pBS->invalidRepsDone[index];
	}
    repsNeeded = validRepsNeeded + invalidRepsNeeded;
	if (repsDone >= repsNeeded) {                               // finished with one side?
		attendLoc = 1 - attendLoc;                              // move to the other side
		for (index = 0; index < pBS->changes; index++) {        // clear the number of reps done and undone
			pBS->validRepsDone[index] = pBS->invalidRepsDone[index] = 0;
            undone[index] = pBS->validReps[index];
            undone[index + pBS->changes] = pBS->invalidReps[index];
		}
        repsDone = pBS->instructDone = pBS->validPrimingDone = pBS->invalidPrimingDone = 0;
		if (++(pBS->sidesDone) >= kLocations) {                 // finished with both sides?
			pBS->blocksDone++;                                  // move to the next block
			pBS->sidesDone = 0;                                 // clear the number of sides done
		}
	}
	if (pBS->blocksDone >= pBS->blockLimit) {                   // finished with all blocks?
		return NO;                                              // time to stop
	}

// determine target onset time and whether it is a catch trial

// Pick a stimulus count for the target, using an exponential distribution

	stimulusMS = [[task defaults] integerForKey:CRStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:CRInterstimMSKey];
	minTargetMS = [[task defaults] integerForKey:CRMinTargetMSKey];
	maxTargetMS = [[task defaults] integerForKey:CRMaxTargetMSKey];
	meanTargetMS = [[task defaults] integerForKey:CRMeanTargetMSKey];
	reactMS = [[task defaults] integerForKey:CRRespTimeMSKey]; 

// Instruction trial or priming trial?
    
	trial.instructTrial = (pBS->instructDone < pBS->instructTrials);
    
    // default values
    trial.validTrial = YES;
    trial.orientationChangeDeg = rand() % (pBS->changes);
    
    if (!trial.instructTrial) {
        if (pBS->validPrimingDone < pBS->validPrimingTrials) {
            trial.primingTrial = YES;
            trial.validTrial = YES;
        }
        else if (pBS->invalidPrimingDone < pBS->invalidPrimingTrials) {
            trial.primingTrial = YES;
            trial.validTrial = NO;
        }
        else {
            trial.primingTrial = NO;
            
            count = rand() % (repsNeeded - repsDone);
            for (pUndone = undone, repSum = -1, index = -1; repSum < count; index++) {
                if (index + 1 >= pBS->changes) {          // transitioning from valids to invalids
                    index = -1;
                    trial.validTrial = NO;
                }
                repSum += *pUndone++;
            }
            trial.orientationChangeIndex = index;
        }
    }

    
// Decide which orientation change to do, and whether it will be valid or invalid
    
//    count = rand() % ((trial.instructTrial) ? validRepsNeeded : repsNeeded - repsDone);    // instructs must be valid
//    trial.validTrial = YES;
//    for (pUndone = undone, repSum = -1, index = -1; repSum < count; index++) {
//        if (index + 1 >= pBS->changes) {          // transitioning from valids to invalids
//            index = -1;
//            trial.validTrial = NO;
//        }
//       repSum += *pUndone++;
//    }
//	trial.orientationChangeIndex = index;
    
	trial.attendLoc = attendLoc;
	trial.correctLoc = (trial.validTrial) ? attendLoc : 1 - attendLoc;
    if (trial.catchTrial) {
        trial.rewardMS = [[task defaults] integerForKey:CRCatchRewardMSKey];
    }
    else {
        trial.rewardMS = (trial.validTrial) ? blockStatus.validReward[0] : blockStatus.invalidReward[0];
    }
    
// Decide whether to use uniform or exponential distribution of target times

	meanRateHz = 1000.0 / (stimulusMS + interstimMS);
    maxTargetIndex = [CRUtilities maxTargetIndex];
	maxStimIndex = (maxTargetMS + reactMS) / 1000.0 * meanRateHz + 1;

    if (trial.instructTrial || trial.primingTrial) {
        trial.catchTrial = NO;
    }
    else {
        trial.catchTrial = (rand() % 100) < [[task defaults] floatForKey:CRCatchTrialPCKey];
    }
    // Pick a count for the target stimulus, earliest possible position is 1
    
    if (trial.catchTrial) {
        trial.targetOnTimeMS = maxTargetMS;
        trial.targetIndex = maxTargetIndex + 1;
        trial.numStim = maxTargetIndex + reactMS / 1000.0 * meanRateHz + 1;
   }
    else {
        switch ([[task defaults] integerForKey:CRStimDistributionKey]) {
        case kUniform:
            targetIndex = round(((minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1))) / 1000.0) * meanRateHz);
            break;
        case kExponential:
        default:

    /*
        To minimize the lower occurrence of the first target caused by roundoff,
        the exponential pdf is advanced by half the stimulus period (i.e., stimulus duration + interstimulus interval).
        To make the mean target onset time closer to what is specified by the user, the lambda of the exponential
        is scaled by (mean target onset - minimum target onset + half the stimulus period).
    */
            lambda = log(2.0) / (meanTargetMS - minTargetMS) / 1000.0;          // lambda of exponential distribution
            stimProbTimes10000 = MAX(1, 10000.0 * (1.0 - exp(-lambda * (stimulusMS + interstimMS) / 1000.0)));
            firstTargetIndex = MAX(1, ceil(minTargetMS / 1000.0 / meanRateHz));
            targetIndex = firstTargetIndex - 1;
            do {
                if (++targetIndex > maxTargetIndex) {
                    targetIndex = firstTargetIndex;
                }
            } while ((rand() % 10000) >= stimProbTimes10000 || targetIndex < 1);
            trial.targetIndex = targetIndex;
            trial.numStim = targetIndex + reactMS / 1000.0 * meanRateHz + 1;
            break;
        }
        trial.targetOnTimeMS = targetIndex * 1000.0 / meanRateHz;
        trial.targetIndex = targetIndex;
        trial.numStim = targetIndex + reactMS / 1000.0 * meanRateHz + 1;
    }
	trial.orientationChangeDeg = pBS->orientationChangeDeg[trial.orientationChangeIndex];
	return YES;
}

@end
