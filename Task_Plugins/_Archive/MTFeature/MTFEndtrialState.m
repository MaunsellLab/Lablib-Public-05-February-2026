//
//  MTFEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MTFEndtrialState

- (long)juiceMS;
{
	long juiceMS, meanJuice, stimulusMS, interstimMS, trialDuration;
	double rewardMinMS, rewardMaxMS, tempVar, minT, maxT, tau, meanRateHz;
		
	if (![[task defaults] boolForKey:MTFVarRewardOnKey]) {
		juiceMS = [[task defaults] integerForKey:MTFRewardMSKey];
	}
	else {
		minT = [[task defaults] floatForKey:MTFStimLeadMSKey];
		maxT = [[task defaults] floatForKey:MTFMaxTargetMSKey];
		if (minT >= maxT) {
			juiceMS = [[task defaults] integerForKey:MTFRewardMSKey];
			meanJuice = [[task defaults] integerForKey:MTFRewardMSKey];
		}
		else {
			rewardMinMS = [[task defaults] floatForKey:MTFVarRewardMinMSKey];
			rewardMaxMS = [[task defaults] floatForKey:MTFVarRewardMaxMSKey];
			tau = [[task defaults] floatForKey:MTFVarRewardTCKey];
			stimulusMS = [[task defaults] integerForKey:MTFStimDurationMSKey]; 
			interstimMS = [[task defaults] integerForKey:MTFInterstimMSKey];
			meanRateHz = 1000.0 / (stimulusMS + interstimMS);
			trialDuration = trial.numStim * 1000.0 / meanRateHz;
			tempVar = rewardMinMS - ((rewardMinMS - rewardMaxMS) / (exp(minT/tau) - exp(maxT/tau))) * exp(minT/tau);
			juiceMS = ((rewardMinMS - rewardMaxMS)/(exp(minT/tau) - exp(maxT/tau))) * exp(trialDuration/tau) + tempVar;
			meanJuice = (rewardMaxMS - rewardMinMS) * tau / (maxT - minT) + tempVar;
		}
		[[task defaults] setInteger:meanJuice forKey:MTFVarRewardMeanKey];
		juiceMS = MAX(rewardMinMS, MIN(rewardMaxMS, juiceMS));
	}	
	return juiceMS;
}

- (void)stateAction;
{
	long trialCertify, longValue;
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

	trialCertify = 0;
	if (![[stimuli monitor] success]) {
		trialCertify |= (0x1 << kCertifyVideoBit);
	}
	expireTime = [LLSystemUtil timeFromNow:0];					// no delay, except for breaks (below)
	switch (eotCode) {
	case kEOTCorrect:
		[self updateTrial:YES certificate:trialCertify];
		[task performSelector:@selector(doJuice:) withObject:self];
		if (trial.instructTrial) {
			blockStatus.instructsDone++;
		}
		if (trialCertify == 0) {
			[stimuli tallyStimuli];
		}
		break;
	case kEOTFailed:
		[self updateTrial:NO certificate:trialCertify];
		if ([[task defaults] boolForKey:MTFDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	case kEOTWrong:
	case kEOTBroke:
	case kEOTFalseAlarm:
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTFBreakPunishMSKey]];
		}
		// Fall through
	default:
		if ([[task defaults] boolForKey:MTFDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}	
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[digitalOut outputEvent:kPlexonTrialEnd withData:0xFFFF]; 
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0, 0.0, 0.0) atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
	if (resetFlag) {
		reset();
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping) {						// Requested to stop
        [task setMode:kTaskIdle];
	}
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MTFIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MTFIntertrial"];
	}
	else {
		return nil;
	}
}

- (void)updateTrial:(BOOL)correct certificate:(long)trialCertify;
{
	QuestResults qResults;
	float value = (trial.experimentType == kExpAttend) ? 
					fabs(trial.directionChangeDeg) : trial.targetCoherencePC;
	
	if (trialCertify != 0 || trial.catchTrial) {
		return;
	}
	QuestUpdate(q, kQUESTCondition, value, correct);
	q->thresholdEstimate[kQUESTCondition] = QuestMean(q, kQUESTCondition);
	NSLog(@"Tested %.2f(%@); threshold %.2f +/- %.2f (n = %d)", value, (correct) ? @"Correct" : @"Wrong",
		  q->thresholdEstimate[kQUESTCondition], q_error(q->qConds[kQUESTCondition]), 
		  q->qConds[kQUESTCondition]->trialsTotal);
	qResults.trials = q->qConds[kQUESTCondition]->trialsTotal;
	qResults.threshold = q->thresholdEstimate[kQUESTCondition];
	qResults.confidenceInterval = q_error(q->qConds[kQUESTCondition]);
	[[task dataDoc] putEvent:@"questResults" withData:(void *)&qResults];
//	[[task defaults] setFloat:qResults.threshold forKey:((trial.experimentType == kExpAttend) ?
//														 MTFDirThresholdGuessKey : MTFCohThresholdGuessPCKey)];
}

@end
