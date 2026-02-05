//
//  MTANIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANIntertrialState.h"
#import "UtilityFunctions.h"

@implementation MTANIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch instruct, attendLoc numStim targ0 targ1 targ2");
	NSLog(@"%d %d %d   %d %d %d %d\n", trial.catchTrial, trial.instructTrial, trial.attendLoc,
		trial.numStim, trial.targetIndices[0], trial.targetIndices[1], trial.targetIndices[2]);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANIntertrialMSKey]];
	eotCode = extendedEotCode = kEOTCorrect;		// default eot code is correct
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
	long index, stim, state, maxTargetIndex, maxStimIndex, stimProbTimes10000;
	long stimulusMS, interstimMS, reactMS, rewardMS;
	float estimate[kAttendStates], maxTargetS, meanTargetS, meanRateHz, lambda;
	
	updateBlockStatus();
	if (blockStatus.blocksDone >= blockStatus.blockLimit) {		// finished all blocks
		return NO;
	}
	trial.attendState = blockStatus.attendState;
	trial.attendLoc = blockStatus.attendLoc;
	trial.instructTrial = blockStatus.instructsDone < [[task defaults] floatForKey:MTANNumInstructTrialsKey];
	trial.directionsDeg[kPreferredGabor] = [[task defaults] floatForKey:MTANDirectionDegKey];
	trial.directionsDeg[kNullGabor] = trial.directionsDeg[kPreferredGabor] - 180.0;
	trial.directionsDeg[kOutsideGabor] = trial.directionsDeg[kPreferredGabor];
	for (state = 0; state < kAttendStates; state++) {
		trial.directionsDeg[state] = [[task defaults] floatForKey:MTANDirectionDegKey] + 180.0 * (state % 2);
		if (state == kAttOutInter) {
			trial.directionsDeg[state] += 90.0;
		}
		estimate[state] = (q->qConds[state]->trialsTotal > 0) ? q->thresholdEstimate[state] :
					[[task defaults] floatForKey:MTANQuestGuessDegKey];
		trial.targetDirectionChangesDeg[state] = 
				MAX(0, estimate[state] + estimate[state] * 
				(rand() % 1000) * [[task defaults] integerForKey:MTANQuestJitterPCKey] / 100000.0);
		trial.targetDirectionsDeg[state] = trial.directionsDeg[state] + ((rand() % 2) * 2 - 1) *
									trial.targetDirectionChangesDeg[state];
		trial.directionsDeg[state] += (trial.directionsDeg[state] > 0.0) ? 0.0 : 360.0;
		trial.directionsDeg[state] -= (trial.directionsDeg[state] < 360.0) ? 0.0 : 360.0;
		trial.targetDirectionsDeg[state] += (trial.targetDirectionsDeg[state] > 0.0) ? 0.0 : 360.0;
		trial.targetDirectionsDeg[state] -= (trial.targetDirectionsDeg[state] < 360.0) ? 0.0 : 360.0;
	}

// Get the target directions
	NSLog(@"Thresholds:\t\t%5.0f %5.0f %5.0f %5.0f %5.0f", 
		  estimate[0], estimate[1], estimate[2], estimate[3], estimate[4]);
	NSLog(@"Directions:\t\t%5.0f %5.0f %5.0f %5.0f %5.0f", 
		  trial.directionsDeg[0], trial.directionsDeg[1], trial.directionsDeg[2], 
		  trial.directionsDeg[3], trial.directionsDeg[4]);
	NSLog(@"Changes:\t\t\t%5.0f %5.0f %5.0f %5.0f %5.0f", 
		  trial.targetDirectionChangesDeg[0], trial.targetDirectionChangesDeg[1], trial.targetDirectionChangesDeg[2], 
		  trial.targetDirectionChangesDeg[3], trial.targetDirectionChangesDeg[4]);
	NSLog(@"Targets:\t\t\t%5.0f %5.0f %5.0f %5.0f %5.0f", 
		  trial.targetDirectionsDeg[0], trial.targetDirectionsDeg[1], trial.targetDirectionsDeg[2], 
		  trial.targetDirectionsDeg[3], trial.targetDirectionsDeg[4]);
	
	for (state = 0; state < kAttendStates; state++) {
	}
	
	// Pick a stimulus count for the target, using an exponential distribution

	stimulusMS = [[task defaults] integerForKey:MTANStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:MTANInterstimMSKey];
	maxTargetS = [[task defaults] integerForKey:MTANMaxTargetMSKey] / 1000.0;
	meanTargetS = [[task defaults] integerForKey:MTANMeanTargetMSKey] / 1000.0;
	reactMS = [[task defaults] integerForKey:MTANRespTimeMSKey]; 
	rewardMS = [[task defaults] integerForKey:MTANRewardMSKey]; 

	lambda = log(2.0) / meanTargetS;	// lambda of exponential distribution
	stimProbTimes10000 = 10000.0 * (1.0 - exp(-lambda * (stimulusMS + interstimMS) / 1000.0)); 
	meanRateHz = 1000.0 / (stimulusMS + interstimMS);
	maxTargetIndex = maxTargetS * meanRateHz; 		// last position for target
	maxStimIndex = (maxTargetS + reactMS / 1000.0) * meanRateHz + 1;

// Pick a count for the target stimulus, earliest possible position is 1 

	for (index = 1; index < maxTargetIndex; index++) {
		if ((rand() % 10000) < stimProbTimes10000) {
			break;
		}
	}
	if (index >= maxTargetIndex && trial.instructTrial) {	// no catch trial on instruct trial
		index = maxTargetIndex - 1;
	}
	trial.catchTrial = (index >= maxTargetIndex);			// is this a catch trial?
	if (trial.catchTrial) {	
		trial.numStim = maxStimIndex;
		trial.targetIndices[trial.attendLoc] = maxStimIndex + 1;
	}
	else {
		trial.targetIndices[trial.attendLoc] = index;
		trial.numStim = index + reactMS / 1000.0 * meanRateHz + 1;
	}

// Pick a count for the distractor stimulus, earliest possible position is 1

	lambda = log(2.0) / ([[task defaults] floatForKey:MTANMeanDistractorMSKey] / 1000.0);	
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
	return YES;
}

@end
