//
//  DCIntertrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCIntertrialState.h"
#import "UtilityFunctions.h"


@implementation DCIntertrialState

- (void)dumpTrial;
{
	NSLog(@"\n catch numStim targetIndex distIndex stimSpeed");
	NSLog(@"%d %ld %ld  %.1f\n", trial.catchTrial,
		trial.numStim, trial.targetIndex, trial.stimulusSpeed);
}

- (void)stateAction;
{
	expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:DCIntertrialMSKey]];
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

    return @"DCIntertrial";
}

- (LLState *)nextState {

    if ([task mode] == kTaskIdle) {
        eotCode = kEOTQuit;
        return [[task stateSystem] stateNamed:@"Endtrial"];;
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [[task stateSystem] stateNamed:@"DCStarttrial"];
    }
    return nil;
}

- (BOOL)selectTrial;
{
	long index, maxTargetIndex, maxStimIndex;
//	long stimProbTimes10000;
	long stimulusMS, interstimMS, reactMS, rewardMS;
	long minTargetMS, maxTargetMS, meanTargetMS;
	long stimDistribution;
	BOOL isCatchTrial;
	float minTargetS, maxTargetS, meanTargetS, meanRateHz, lambda;

	float u, targetOnsetS;
	float catchTrialPC, catchTrialMaxPC;
	extern long argRand;
	
	updateBlockStatus();

	if (blockStatus.blocksDone >= blockStatus.blockLimit) {
		return NO;
	}


// determin target onset time and whether it is a catch trial

// Pick a stimulus count for the target, using an exponential distribution

	stimulusMS = [[task defaults] integerForKey:DCStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:DCInterstimMSKey];
	minTargetMS = [[task defaults] integerForKey:DCMinTargetMSKey];
	maxTargetMS = [[task defaults] integerForKey:DCMaxTargetMSKey];
	meanTargetMS = [[task defaults] integerForKey:DCMeanTargetMSKey];
	minTargetS = minTargetMS / 1000.0;
	maxTargetS = maxTargetMS / 1000.0;
	meanTargetS = meanTargetMS / 1000.0;
	reactMS = [[task defaults] integerForKey:DCRespTimeMSKey]; 
	rewardMS = [[task defaults] integerForKey:DCRewardMSKey]; 

	catchTrialPC = [[task defaults] floatForKey:DCCatchTrialPCKey]; 
	catchTrialMaxPC = [[task defaults] floatForKey:DCCatchTrialMaxPCKey]; 

// Decide whether to use uniform or exponential distribution
	stimDistribution = [[task defaults] integerForKey:DCStimDistributionKey];
	
	meanRateHz = 1000.0 / (stimulusMS + interstimMS);
	maxTargetIndex = maxTargetS * meanRateHz; 		// last position for target
	maxStimIndex = (maxTargetS + reactMS / 1000.0) * meanRateHz + 1;

	isCatchTrial = NO;
	switch (stimDistribution){
	case kUniform:
		index = round(((minTargetMS + (rand() % (maxTargetMS - minTargetMS +1))) / 1000.0) * meanRateHz);
		if ((rand() % 1000) < (catchTrialPC * 10.0)) {
			isCatchTrial = YES;
		}
		break;
		
	case kExponential:
/*	Math on the distribution of target onset time
	lambda = log(2) / mean_T;
	f = lambda * exp(-lambda * t);		exponential pdf
	F = 1 - exp(-lambda * t);			cdf of f
	F_inv = -log(1 - F) / lambda;		inverse function of F
	
	To minimize the lower occurence of the first target caused by roundoff,
	the exponential pdf is advanced by half the stimulus period (i.e., stimulus duration + interstimulus interval).
	To make the mean target onset time closer to what is specified by the user, the lambda of the exponential
	is scaled by (mean target onset - minimum target onset + half the stimulus period).
*/

		lambda = log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz);	// lambda of exponential distribution
		
		for (;;) {
			u = randUnitInterval(&argRand);			// from Press et al. (1992), use when understood
			targetOnsetS = -1.0 * log(1.0 - u) / lambda + (minTargetS - 0.5 / meanRateHz);
												// inverse cdf of the exponential target onset distribution
		
			if (targetOnsetS > (maxTargetS + 0.5 / meanRateHz)) {
				if ((rand() % 1000) < (catchTrialPC / catchTrialMaxPC * 1000.0)) {
					index = maxTargetIndex;
					isCatchTrial = YES;
					break;
				}
			}
			else {
				index = round(targetOnsetS * meanRateHz);
				break;
			}
		}
		break;
		
	default:
		break;
	}

	trial.targetIndex = index;
	trial.numStim = index + reactMS / 1000.0 * meanRateHz + 1;
	trial.catchTrial = isCatchTrial;
//	NSLog(@"catch trial = %d",isCatchTrial);
	
	trial.stimulusSpeed = [[task defaults] floatForKey:DCStimulusSpeedHzKey];
	trial.directionDeg = [[task defaults] floatForKey:DCDirectionDegKey];
	trial.contrastPC = [[task defaults] floatForKey:DCContrastPCKey];
	trial.nSurround = [[task defaults] integerForKey:DCNumSurStimKey]; ;
	trial.surDistanceDeg = [[task defaults] floatForKey:DCSurroundRadiusDegKey];
	trial.surContrastPC = [[task defaults] floatForKey:DCSurroundContrastPCKey];
	NSLog(@"stim speed = %f",trial.stimulusSpeed);

	do {
		trial.targetDirChangeIndex = rand() % blockStatus.changes;
	} while (blockStatus.repetitionsDone[trial.targetDirChangeIndex] >= blockStatus.repetitions[trial.targetDirChangeIndex]);

	trial.directionChangeDeg = blockStatus.directionChangeDeg[trial.targetDirChangeIndex];
	trial.targetDirectionDeg = trial.directionDeg + trial.directionChangeDeg;
	
	return YES;
}

@end
