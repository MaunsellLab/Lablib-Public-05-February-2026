//
//  MTFIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFIntertrialState.h"
#import "UtilityFunctions.h"

@implementation MTFIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch instruct, numStim targetIndex distIndex direction directionChange coherenceChange");
	NSLog(@"%d %d   %d %d %d   %.1f\n", trial.catchTrial, trial.instructTrial, 
		trial.numStim, trial.targetIndex, trial.directionDeg, trial.directionChangeDeg, trial.targetCoherencePC);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFIntertrialMSKey]];
	eotCode = kEOTCorrect;							// default eot code is correct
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

    return @"MTFIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTForceQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"MTFStarttrial"];
    }
    return nil;
}

- (BOOL)selectTrial;
{
	long index, maxTargetIndex, maxStimIndex, stimProbTimes10000;
	long stimulusMS, interstimMS, reactMS, rewardMS;
	float maxTargetS, meanTargetS, meanRateHz, lambda, change, minTest, maxTest;

	updateBlockStatus();

	if (blockStatus.blocksDone >= blockStatus.blockLimit) {
		return NO;
	}
	trial.experimentType = [[task defaults] integerForKey:MTFExpTypeKey];
	trial.instructTrial = blockStatus.instructsDone < [[task defaults] floatForKey:MTFNumInstructTrialsKey];
//	trial.directionIndex = blockStatus.dirsDoneThisBlock;
	trial.directionIndex = directionIndex;
	trial.directionDeg = [[task defaults] floatForKey:MTFDirectionDegKey] + trial.directionIndex * 180.0;
	while (trial.directionDeg >= 360.0) {
		trial.directionDeg -= 360.0;
	}
	change = QuestQuantile(q, kQUESTCondition);	// get the intensity to test (int rounded)
	NSLog(@"Quest asked for %.2f", change);
	minTest = change - change * [[task defaults] integerForKey:MTFTestJitterDownPCKey] / 100.0;
	maxTest = change + change * [[task defaults] integerForKey:MTFTestJitterUpPCKey] / 100.0;
	change = minTest + (maxTest - minTest) * (rand() % 10000) / 10000.0;
	NSLog(@"  Jittered to %.2f", change);
	switch (trial.experimentType) {
		case kExpAttend:
			change = MAX(0.1, change);	
			change = MAX([[task defaults] floatForKey:MTFMinDirChangeDegKey], change);	
			change = MIN([[task defaults] floatForKey:MTFMaxDirChangeDegKey], change);	
			change *= ((rand() % 2) ? 1.0 : -1.0);		// either direction
			trial.directionChangeDeg = change;
			break;
		case kExpNormalize:
			change = MAX(0.01, change);	
			change = MAX([[task defaults] floatForKey:MTFMinCoherencePCKey], change);	
			change = MIN([[task defaults] floatForKey:MTFMaxCoherencePCKey], change);	
			trial.targetCoherencePC = change;
			break;
	}
	
// Pick a stimulus count for the target, using an exponential distribution

	stimulusMS = [[task defaults] integerForKey:MTFStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:MTFInterstimMSKey];
	maxTargetS = [[task defaults] integerForKey:MTFMaxTargetMSKey] / 1000.0;
	meanTargetS = [[task defaults] integerForKey:MTFMeanTargetMSKey] / 1000.0;
	reactMS = [[task defaults] integerForKey:MTFRespTimeMSKey]; 
	rewardMS = [[task defaults] integerForKey:MTFRewardMSKey]; 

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
	if ((trial.catchTrial = (index >= maxTargetIndex))) {	
		trial.numStim = maxStimIndex;
		trial.targetIndex = maxStimIndex + 1;
	}
	else {
		trial.targetIndex = index;
		trial.numStim = index + reactMS / 1000.0 * meanRateHz + 1;
	}
	return YES;
}

@end
