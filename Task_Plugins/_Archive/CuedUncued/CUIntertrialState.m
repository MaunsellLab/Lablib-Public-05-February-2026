//
//  CUIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUIntertrialState.h"
#import "CUUtilityFunctions.h"


@implementation CUIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch attendLoc numCycles targetIndex");
	NSLog(@"%d %ld %ld %ld\n", trial.catchTrial, trial.attendLoc, trial.numCycles, trial.targetIndex);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CUIntertrialMSKey]];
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

    return @"CUIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kMyEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"CUStarttrial"];
    }
    return nil;
}

// Decide which trial type to do next

- (BOOL)selectTrial;
{
	long maxTargetIndex, index, repsDone, validRepsNeeded, repsNeeded, invalidRepsNeeded, validRepsDone;
	long reactMS, minTargetMS, maxTargetMS, targetOnTimeMS, invalidRepsDone;
	float minTargetS, maxTargetS, meanTargetS, lambda, u, targetOnsetS;
	extern long argRand;
	BlockStatus *pBS = &blockStatus;

// Get parameters for stimuli and check that they are valid

	[CUUtilityFunctions loadBlockParameters];

// Count the number of completed trials for this cue state, and the number completed
    
    validRepsDone = invalidRepsDone = validRepsNeeded = invalidRepsNeeded = 0;
    for (index = 0; index < pBS->numChanges; index++) {
        validRepsDone += pBS->validRepsDone[index];
        invalidRepsDone += pBS->invalidRepsDone[index];
        validRepsNeeded += pBS->validReps[index];
        invalidRepsNeeded += pBS->invalidReps[index];
    }
    repsDone = validRepsDone + invalidRepsDone;
    repsNeeded = validRepsNeeded + invalidRepsNeeded;
    
	if (repsDone >= repsNeeded) {                                   // done with this cue state
		for (index = 0; index < pBS->numChanges; index++) {
			pBS->validRepsDone[index] = pBS->invalidRepsDone[index] = 0;
		}
        pBS->cueState = (pBS->cueState + 1) % kCueStates;
        blockStatus.attendLoc = [CUUtilityFunctions cueStateMapping:blockStatus.cueState];
		pBS->instructDone = 0;
        if (++pBS->cuesDone >= kCueStates) {                       // done with this block
            pBS->cuesDone = 0;
            pBS->blocksDone++;
        }
	}

// If we have done all the requested blocks, return now

	if (pBS->blocksDone >= pBS->blockLimit) {
		return NO;
	}

// Load the needed variables

	minTargetMS = [[task defaults] integerForKey:CUMinTargetMSKey];
	maxTargetMS = [[task defaults] integerForKey:CUMaxTargetMSKey];
	meanTargetS = [[task defaults] integerForKey:CUMeanTargetMSKey] / 1000.0;;
	minTargetS = minTargetMS / 1000.0;
	maxTargetS = maxTargetMS / 1000.0;
	reactMS = [[task defaults] integerForKey:CURespTimeMSKey]; 
	trial.temporalFreqHz = [[task defaults] floatForKey:CUTemporalFreqHzKey];
    if (trial.temporalFreqHz > 0) {
        trial.framesPerCycle = round([[task stimWindow] frameRateHz] / trial.temporalFreqHz);	// force zero crossings
    }
    else {
        trial.framesPerCycle = 0;
    }
    
// Instruction trial? Catch trial?
    
    trial.attendLoc = pBS->attendLoc;
	trial.instructTrial = (pBS->instructDone < pBS->instructTrials);
    trial.catchTrial = (!trial.instructTrial && ((rand() % 100) < [[task defaults] floatForKey:CUCatchTrialPCKey]));

// Pick valid or invalid.  Instruction trials and catch trials must be valid

    if (trial.instructTrial || (invalidRepsDone >= invalidRepsNeeded) || (invalidRepsNeeded == 0)) {
            trial.validTrial = YES;                         // always valid side on cued instruction trials
    }
    else if (validRepsDone >= validRepsNeeded) {            // no valids left to do
        trial.validTrial = NO;
    }
    else if ((previousTrialInvalid || previousTrialInstruct) && (validRepsDone < validRepsNeeded)) {
        trial.validTrial = YES;
    }
    else {
        trial.validTrial = ((rand() % (repsNeeded - validRepsDone - invalidRepsDone)) >
                            ((invalidRepsNeeded - invalidRepsDone) - 1));       
    }
    
// We need to take special action on instruction trials for uncued blocks.  These use valid and invalid
// to flag left and right sides, so we must not force the trial to always be valid.
    
    if (trial.instructTrial && pBS->attendLoc == kCueBoth) {
        trial.validTrial = (rand() % 2);
    }

// Decide which orientation change to do
	
    if (trial.instructTrial) {                      // instruction trials maximally visible
        index = (pBS->numChanges == 1) ? 0 : (pBS->numChanges - 1) - (rand() % (pBS->numChanges  / 2));
    }
    else {
        for (;;) {
            index = rand() % pBS->numChanges;
            if (trial.validTrial) {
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
    trial.change = pBS->changes[trial.changeIndex];
    
// Up until now we've used trial.validTrial to decide whether we are on the left or right for uncued trials,
// at this point, we force the trial to be flagged as valid if it is going to be uncued.
    
    if (pBS->attendLoc < kCueBoth) {
        trial.correctLoc = (trial.validTrial) ? pBS->attendLoc : 1 - pBS->attendLoc;
    }
    else {
        trial.correctLoc = !(trial.validTrial);
        trial.validTrial = YES;
    }

	maxTargetIndex = maxTargetS * trial.temporalFreqHz; 		// last position for target

// Special handling for the case where temporal frequency is zero.  In that case there is one stimulus that is the base and then
// the target stimulus appears
    
    if (trial.temporalFreqHz == 0) {
        trial.targetIndex = 1;
        trial.numCycles = trial.targetIndex + 1;
        
    // Different approaches depending on uniform or exponential distribution of target times
        
        if (trial.catchTrial) {
            trial.targetOnTimeMS = targetOnTimeMS = maxTargetMS;
        }
        else {
            switch ([[task defaults] integerForKey:CUStimDistributionKey]) {
            case kUniform:
                trial.targetOnTimeMS = targetOnTimeMS = minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1));
                break;
            case kExponential:
            default:
                lambda = 1.0 / (meanTargetS - minTargetS);	// lambda of exponential distribution
                do {
                    u = randUnitInterval(&argRand);			// from Press et al. (1992), use when understood
                    targetOnsetS = -1.0 * log(1.0 - u) / lambda + (minTargetS - 0.5 / trial.temporalFreqHz);
                    // inverse cdf of the exponential target onset distribution
                } while (targetOnsetS > maxTargetS); 
                targetOnsetS = maxTargetS;
                trial.targetOnTimeMS = targetOnTimeMS = targetOnsetS * 1000.0;
                break;
            }
        }
    }
    else {
        if (trial.catchTrial) {
            trial.targetIndex = maxTargetIndex;
            targetOnTimeMS = maxTargetMS;
        }
        else if ([[task defaults] integerForKey:CUStimDistributionKey] == kUniform) {
            targetOnTimeMS = minTargetMS + (rand() % (maxTargetMS - minTargetMS + 1));
            trial.targetIndex = round((targetOnTimeMS / 1000.0) * trial.temporalFreqHz);
        }
        
//  To minimize the lower occurence of the first target caused by roundoff,
//  the exponential pdf is advanced by half the stimulus period (i.e., stimulus duration + interstimulus interval).
//  To make the mean target onset time closer to what is specified by the user, the lambda of the exponential
//  is scaled by (mean target onset - minimum target onset + half the stimulus period).
        
        else {
            lambda = 1.0 / (meanTargetS - minTargetS + 0.5 / trial.temporalFreqHz);	// lambda of exp distribution
            do {
                u = randUnitInterval(&argRand);		// from Press et al. (1992), use when understood
                targetOnsetS = -1.0 * log(1.0 - u) / lambda + (minTargetS - 0.5 / trial.temporalFreqHz);
                                                    // inverse cdf of the exponential target onset distribution
            } while (targetOnsetS > (maxTargetS + 0.5 / trial.temporalFreqHz)); 
            trial.targetIndex = round(targetOnsetS * trial.temporalFreqHz);
            targetOnTimeMS = targetOnsetS * 1000;
        }
        trial.targetOnTimeMS = 0;
        trial.numCycles = trial.targetIndex + reactMS / 1000.0 * trial.temporalFreqHz + 1;
    }
    [self selectReward:targetOnTimeMS];
	return YES;
}


    // Calculate the correct amount of reward for this trial

- (void)selectReward:(long)targetOnTimeMS;
{
  	long maxTargetMS, minTargetMS;
	float logTimeFactor, trialTimeFactor, logOriFactor, trialOriFactor;
    NSString *rewardString;
  
	minTargetMS = [[task defaults] integerForKey:CUMinTargetMSKey];
    targetOnTimeMS = MAX(targetOnTimeMS, minTargetMS);
	maxTargetMS = [[task defaults] integerForKey:CUMaxTargetMSKey];
    trial.rewardMS = [[task defaults] integerForKey:CURewardMSKey];

    // Apply time factor
    
    logTimeFactor = logf([[task defaults] floatForKey:CURewardTimeFactorKey]);
    trialTimeFactor = exp(-logTimeFactor + 
                          2.0 * logTimeFactor * (targetOnTimeMS - minTargetMS) / (maxTargetMS - minTargetMS));
    trial.rewardMS *= trialTimeFactor;

    // Apply orientation factor
    
    if (blockStatus.numChanges > 1) {
        logOriFactor = logf([[task defaults] floatForKey:CURewardOrientationFactorKey]);
        trialOriFactor = exp(-logOriFactor + 2.0 * logOriFactor * 
                             (blockStatus.numChanges - trial.changeIndex - 1)
                             / (blockStatus.numChanges - 1));
    }
    else {
        trialOriFactor = 1.0;
    }
    trial.rewardMS *= trialOriFactor;
  
    // For invalid trials, apply invalid multiplier
    
	if (!trial.validTrial && !trial.catchTrial) {
		trial.rewardMS *= [[task defaults] floatForKey:CUInvalidRewardFactorKey];
	}
    
    if ([rewardAverage n] == 0) {
        rewardString = @"";
    }
    else {
        rewardString = [NSString stringWithFormat:@"(%ld coming) Avg reward %.0f ms (n = %.0f)", 
                        trial.rewardMS, [rewardAverage mean], [rewardAverage n]];
    }
//    NSLog(@"timeFactor %.2f; oriFactor %.2f reward %ld ms", trialTimeFactor, trialOriFactor, trial.rewardMS);
   [task performSelector:@selector(doRewardAverage:) withObject:rewardString];
}

@end
