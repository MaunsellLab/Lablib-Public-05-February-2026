//
//  MTANBIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBIntertrialState.h"
#import "UtilityFunctions.h"

@implementation MTANBIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch instruct attendLoc numStim targ0 targ1 targ2 reward");
	NSLog(@"%4d %7d %8ld %9ld %5ld %5ld %5ld %6ld\n", trial.catchTrial, trial.instructTrial, trial.attendLoc,
		trial.numStim, trial.targetIndices[0], trial.targetIndices[1], trial.targetIndices[2], trial.rewardMS);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANBIntertrialMSKey]];
	eotCode = extendedEotCode = kEOTCorrect;		// default eot code is correct
	brokeDuringStim = NO;				// flag for fixation break during stimulus presentation	

	if (![self selectTrial]) {
		[task setMode:kTaskIdle];					// all blocks have been done
		return;
	}
	[[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
	[self dumpTrial];
	[stimuli makeStimList:&trial];
//	[stimuli dumpStimList];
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
	long index, stim, state, maxTargetIndex, stimProbTimes10000, trialDurationMS;
	long stimulusMS, interstimMS, reactMS, rewardMinMS, rewardMaxMS;
	float estimate, maxTargetS, meanTargetS, meanRateHz, lambda, minT, maxT, tau;
    NSString *rewardString;
	
	updateBlockStatus();
	if (blockStatus.blocksDone >= blockStatus.blockLimit) {		// finished all blocks
		return NO;
	}
	trial.attendState = blockStatus.attendState;
	trial.attendLoc = blockStatus.attendLoc;
	trial.instructTrial = blockStatus.instructsDone < [[task defaults] floatForKey:MTANBNumInstructTrialsKey];

	for (stim = 0; stim < kNumStim; stim++) {
		if (stim < kOutGabor) {						// in directions always preferred or null
			trial.directionsDeg[stim] = [[task defaults] floatForKey:MTANBDirectionDegKey] - stim * 180.0;	
			trial.dirTypes[stim] = stim;
			state = stim;							// get performace estimate for this stimulus
		}
		else {
			switch (trial.attendState) {
				case kAttInLoc0:
					trial.dirTypes[kOutGabor] = kInterDirection;
					trial.directionsDeg[kOutGabor] = trial.directionsDeg[kInGabor0] + 90.0;
					break;
				case kAttInLoc1:
					trial.dirTypes[kOutGabor] = kInterDirection;
					trial.directionsDeg[kOutGabor] = trial.directionsDeg[kInGabor0] + 90.0;
					break;
				case kAttOutPreferred:
					trial.dirTypes[kOutGabor] = kPreferredDirection;
					trial.directionsDeg[kOutGabor] = trial.directionsDeg[kInGabor0];
					break;
				case kAttOutNull:
					trial.dirTypes[kOutGabor] = kNullDirection;
					trial.directionsDeg[kOutGabor] = trial.directionsDeg[kInGabor0] - 180.0;
					break;
				case kAttOutInter:
					trial.dirTypes[kOutGabor] = kInterDirection;
					trial.directionsDeg[kOutGabor] = trial.directionsDeg[kInGabor0] + 90.0;
					break;
			}
			state = trial.attendState;
		}
		estimate = (q[state]->qConds[0]->trialsTotal > 0) ? q[state]->thresholdEstimate[0] :
						[[task defaults] floatForKey:MTANBQuestGuessDegKey];
		trial.targetDirectionChangesDeg[stim] = MAX(0, estimate + estimate * 
						(rand() % 1000) * [[task defaults] integerForKey:MTANBQuestJitterPCKey] / 100000.0);
		trial.directionsDeg[stim] += (trial.directionsDeg[stim] > 0.0) ? 0.0 : 360.0;
		trial.directionsDeg[stim] -= (trial.directionsDeg[stim] < 360.0) ? 0.0 : 360.0;
		trial.targetDirectionChangesDeg[stim] += (trial.targetDirectionChangesDeg[stim] > 0.0) ? 0.0 : 360.0;
		trial.targetDirectionChangesDeg[stim] -= (trial.targetDirectionChangesDeg[stim] < 360.0) ? 0.0 : 360.0;
	}
	
// Pick a stimulus count for the target, using an exponential distribution

	stimulusMS = [[task defaults] integerForKey:MTANBStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:MTANBInterstimMSKey];
	maxTargetS = [[task defaults] integerForKey:MTANBMaxTargetMSKey] / 1000.0;
	meanTargetS = [[task defaults] integerForKey:MTANBMeanTargetMSKey] / 1000.0;
	reactMS = [[task defaults] integerForKey:MTANBRespTimeMSKey]; 
	minT = [[task defaults] floatForKey:MTANBStimLeadMSKey];
	maxT = [[task defaults] floatForKey:MTANBMaxTargetMSKey];

	lambda = log(2.0) / meanTargetS;	// lambda of exponential distribution
	stimProbTimes10000 = 10000.0 * (1.0 - exp(-lambda * (stimulusMS + interstimMS) / 1000.0)); 
	meanRateHz = 1000.0 / (stimulusMS + interstimMS);
	maxTargetIndex = MAX(2, maxTargetS * meanRateHz); 		// last allowed index  for target

// Decide whether this should be a catch trial
    
	if (trial.instructTrial || [[task defaults] boolForKey:MTANBTrainingModeKey]) {
        trial.catchTrial = NO;
    }
    else {
        trial.catchTrial = (rand() % 100) < [[task defaults] floatForKey:MTANBCatchTrialPCKey];
    }
    
// Pick a count for the target stimulus, earliest possible position is 1 

    index = 0;
    if (trial.catchTrial) {
		trial.numStim = maxTargetIndex;
		trial.targetIndices[trial.attendLoc] = maxTargetIndex + 1;
    }
    else {
        do {
            index = (index % (maxTargetIndex - 1)) + 1;
        } while ((rand() % 10000) >= stimProbTimes10000);
		trial.targetIndices[trial.attendLoc] = index;
		trial.numStim = index + reactMS / 1000.0 * meanRateHz + 1;
    }
    
    NSLog(@"Catch %d; Target Index %ld; Max Target Index %ld",  trial.catchTrial, index, maxTargetIndex);
	
// Pick a count for the distractor stimulus, earliest possible position is 1

	lambda = log(2.0) / ([[task defaults] floatForKey:MTANBMeanDistractorMSKey] / 1000.0);	
	for (stim = 0; stim < kNumStim; stim++) {
		if (stim == trial.attendLoc) {
			continue;
		}
		stimProbTimes10000 = 10000.0 * (1.0 - exp(-lambda * (stimulusMS + interstimMS) / 1000.0)); 
		for (index = 1; index < maxTargetIndex; index++) {
			if ((rand() % 10000) < stimProbTimes10000) {
				break;
			}
		}
		trial.targetIndices[stim] = index;
	}

	trial.rewardMS = [[task defaults] integerForKey:MTANBRewardMSKey];
//	meanJuiceMS = [[task defaults] integerForKey:MTANBRewardMSKey];
	if ([[task defaults] boolForKey:MTANBDoVarRewardsKey] && (minT < maxT)) {
		rewardMinMS = [[task defaults] floatForKey:MTANBVarRewardMinMSKey];
		rewardMaxMS = [[task defaults] floatForKey:MTANBVarRewardMaxMSKey];
		tau = [[task defaults] floatForKey:MTANBVarRewardTCMSKey];
		trialDurationMS = trial.numStim * 1000.0 / meanRateHz;
        trial.rewardMS = rewardMinMS + (rewardMaxMS - rewardMinMS) * exp(-(maxT - trialDurationMS) / tau);

        
        
//        trial.rewardMS = rewardMaxMS - exp(-(trialDurationMS - minT) / tau) * (rewardMaxMS - rewardMinMS);
        if ([rewardAverage n] == 0) {
            rewardString = @"";
        }
        else {
            rewardString = [NSString stringWithFormat:@"Avg reward %.0f ms (n = %.0f)", [rewardAverage mean], [rewardAverage n]];
        }
        [task performSelector:@selector(doRewardAverage:) withObject:rewardString];
        NSLog(@"trial duration %.1f s; reward %ld ms", trialDurationMS / 1000.0, trial.rewardMS);

	}		
		
	return YES;
}

@end
