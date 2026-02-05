//
//  OCIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCIntertrialState.h"
#import "UtilityFunctions.h"


@implementation OCIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch attendLoc numCycles targetIndex");
	NSLog(@"%d %ld %ld %ld\n", trial.catchTrial, trial.attendLoc, trial.numCycles, trial.targetIndex);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCIntertrialMSKey]];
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

    return @"OCIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kMyEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"OCStarttrial"];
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

	loadBlockParameters();
    if (pBS->numChanges[kOri] == 0 && pBS->numChanges[kSF] == 0) {
        NSLog(@"No changes requested for either task");
        pBS->blocksDone = pBS->blockLimit;
        return NO;
    }

// Check whether it's time to change sides or tasks
    
    validRepsDone = invalidRepsDone = validRepsNeeded = invalidRepsNeeded = 0;
	for (index = 0; index < pBS->numChanges[trial.taskType]; index++) {
		validRepsDone += pBS->validRepsDone[trial.taskType][index];
        invalidRepsDone += pBS->invalidRepsDone[trial.taskType][index];
		validRepsNeeded += pBS->validReps[trial.taskType][index];
		invalidRepsNeeded += pBS->invalidReps[trial.taskType][index];
	}
    repsDone = validRepsDone + invalidRepsDone;
    repsNeeded = validRepsNeeded + invalidRepsNeeded;
	if (repsDone >= repsNeeded) {                                   // done with this side
		for (index = 0; index < pBS->numChanges[trial.taskType]; index++) {
			pBS->validRepsDone[trial.taskType][index] = pBS->invalidRepsDone[trial.taskType][index] = 0;
		}
		pBS->instructDone = 0;
		pBS->attendLoc = 1 - pBS->attendLoc;                        // change to other side
        if (++pBS->sidesDone >= kLocations) {                       // done with this task
            pBS->sidesDone = 0;
            if (pBS->numChanges[1 - trial.taskType] > 0) {          // if there are changes for the other task...
                pBS->taskType = 1 - pBS->taskType;                  // change to other task
                trial.taskType = pBS->taskType;
                if (++pBS->tasksDone >= kTasks) {
                    pBS->tasksDone = 0;
                    pBS->blocksDone++;
                }
            }
            else {                                                  // no changes other task, just move to next block
                pBS->tasksDone = 0;
                pBS->blocksDone++;
           }
        }
	}

// If we have done all the requested blocks, return now

	if (pBS->blocksDone >= pBS->blockLimit) {
		return NO;
	}

// Load the needed variables

	minTargetMS = [[task defaults] integerForKey:OCMinTargetMSKey];
	maxTargetMS = [[task defaults] integerForKey:OCMaxTargetMSKey];
	meanTargetS = [[task defaults] integerForKey:OCMeanTargetMSKey] / 1000.0;;
	minTargetS = minTargetMS / 1000.0;
	maxTargetS = maxTargetMS / 1000.0;
	reactMS = [[task defaults] integerForKey:OCRespTimeMSKey]; 
	trial.temporalFreqHz = [[task defaults] floatForKey:OCTemporalFreqHzKey];
    if (trial.temporalFreqHz > 0) {
        trial.framesPerCycle = round([[task stimWindow] frameRateHz] / trial.temporalFreqHz);	// force zero crossings
    }
    else {
        trial.framesPerCycle = 0;
    }
    
// Instruction trial? Catch trial?
    
	trial.instructTrial = (pBS->instructDone < pBS->instructTrials);
    trial.catchTrial = (!trial.instructTrial && ((rand() % 100) < [[task defaults] floatForKey:OCCatchTrialPCKey]));

// Decide whether it will be valid or invalid.  Instruction trials and catch trials must be valid

    if (trial.instructTrial || (invalidRepsDone >= invalidRepsNeeded) || (invalidRepsNeeded == 0)) {  
        trial.validTrial = YES;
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

// Decide which orientation or SF change to do
	
    if (trial.instructTrial) {                      // instruction trials maximally visible
        if (pBS->numChanges[trial.taskType] == 1) {
            index = 0;
        }
        else {
            index = (pBS->numChanges[trial.taskType] - 1) - (rand() % (pBS->numChanges[trial.taskType]  / 2));
        }
    }
    else {
        for (;;) {
            index = rand() % pBS->numChanges[trial.taskType];
            if (trial.validTrial) {
                if (pBS->validRepsDone[trial.taskType][index] < pBS->validReps[trial.taskType][index]) {
                    break;
                }
            }
            else {
                if (pBS->invalidRepsDone[trial.taskType][index] < pBS->invalidReps[trial.taskType][index]) {
                    break;
                }
            }
        }
    }
	trial.changeIndex = index;
    trial.change = pBS->changes[trial.taskType][trial.changeIndex];
	trial.attendLoc = pBS->attendLoc;
	trial.correctLoc = (trial.validTrial) ? pBS->attendLoc : 1 - pBS->attendLoc;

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
            switch ([[task defaults] integerForKey:OCStimDistributionKey]) {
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
        else if ([[task defaults] integerForKey:OCStimDistributionKey] == kUniform) {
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
    SEL selector = NSSelectorFromString(@"doRewardAverage:");
  
	minTargetMS = [[task defaults] integerForKey:OCMinTargetMSKey];
    targetOnTimeMS = MAX(targetOnTimeMS, minTargetMS);
	maxTargetMS = [[task defaults] integerForKey:OCMaxTargetMSKey];
    trial.rewardMS = [[task defaults] integerForKey:OCRewardMSKey];

    // Apply time factor
    
    logTimeFactor = logf([[task defaults] floatForKey:OCRewardTimeFactorKey]);
    trialTimeFactor = exp(-logTimeFactor + 
                          2.0 * logTimeFactor * (targetOnTimeMS - minTargetMS) / (maxTargetMS - minTargetMS));
    trial.rewardMS *= trialTimeFactor;

    // Apply orientation factor
    
    if (blockStatus.numChanges[trial.taskType] > 1) {
        logOriFactor = logf([[task defaults] floatForKey:OCRewardOrientationFactorKey]);
        trialOriFactor = exp(-logOriFactor + 2.0 * logOriFactor * 
                             (blockStatus.numChanges[trial.taskType] - trial.changeIndex - 1)
                             / (blockStatus.numChanges[trial.taskType] - 1));
    }
    else {
        trialOriFactor = 1.0;
    }
    trial.rewardMS *= trialOriFactor;
  
    // For invalid trials, apply invalid multiplier
    
	if (!trial.validTrial && !trial.catchTrial) {
		trial.rewardMS *= [[task defaults] floatForKey:OCInvalidRewardFactorKey];
	}
    
    if ([rewardAverage n] == 0) {
        rewardString = @"";
    }
    else {
        rewardString = [NSString stringWithFormat:@"(%ld coming) Avg reward %.0f ms (n = %.0f)", 
                        trial.rewardMS, [rewardAverage mean], [rewardAverage n]];
    }
//    NSLog(@"timeFactor %.2f; oriFactor %.2f reward %ld ms", trialTimeFactor, trialOriFactor, trial.rewardMS);
   [task performSelector:selector withObject:rewardString];
}

@end
