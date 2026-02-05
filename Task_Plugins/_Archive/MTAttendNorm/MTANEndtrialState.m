//
//  MTANEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MTANEndtrialState

- (long)juiceMS;
{
	long juiceMS, meanJuice, stimulusMS, interstimMS, trialDuration;
	float rewardMinMS, rewardMaxMS, tempVar, minT, maxT, tau, meanRateHz;
	
	if (![[task defaults] boolForKey:MTANDoVarRewardsKey]) {
		juiceMS = [[task defaults] integerForKey:MTANRewardMSKey];
	}
	else {
		minT = [[task defaults] floatForKey:MTANStimLeadMSKey];
		maxT = [[task defaults] floatForKey:MTANMaxTargetMSKey];
		if (minT >= maxT) {
			juiceMS = [[task defaults] integerForKey:MTANRewardMSKey];
			meanJuice = [[task defaults] integerForKey:MTANRewardMSKey];
		}
		else {
			rewardMinMS = [[task defaults] floatForKey:MTANVarRewardMinMSKey];
			rewardMaxMS = [[task defaults] floatForKey:MTANVarRewardMaxMSKey];
			tau = [[task defaults] floatForKey:MTANVarRewardTCMSKey];
			stimulusMS = [[task defaults] integerForKey:MTANStimDurationMSKey]; 
			interstimMS = [[task defaults] integerForKey:MTANInterstimMSKey];
			meanRateHz = 1000.0 / (stimulusMS + interstimMS);
			trialDuration = trial.numStim * 1000.0 / meanRateHz;
			tempVar = rewardMinMS - ((rewardMinMS - rewardMaxMS) / (exp(minT/tau) - exp(maxT/tau))) * exp(minT/tau);
			juiceMS = ((rewardMinMS - rewardMaxMS)/(exp(minT/tau) - exp(maxT/tau))) * exp(trialDuration/tau) + tempVar;
			meanJuice = (rewardMaxMS - rewardMinMS) * tau / (maxT - minT) + tempVar;
		}
		[[task defaults] setInteger:meanJuice forKey:MTANVarRewardMeanKey];
		juiceMS = MAX(rewardMinMS, MIN(rewardMaxMS, juiceMS));
	}	
	return juiceMS;
}

- (void)stateAction {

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
			[task performSelector:@selector(doJuice:) withObject:self];
			if (trial.instructTrial) {
				blockStatus.instructsDone++;
			}
			if (trialCertify == 0) {
				[stimuli tallyStimuli];
				/*			NSLog(@"StimDone: %d %d", repsDoneAtLoc(0), repsDoneAtLoc(1));
				 NSLog(@"stim: %5d%5d%5d%5d%5d%5d%5d%5d",
				 stimDone[0][0], stimDone[0][1], stimDone[0][2], stimDone[0][3], 
				 stimDone[0][4], stimDone[0][5], stimDone[0][6], stimDone[0][7]);
				 NSLog(@"      %5d%5d%5d%5d%5d%5d%5d%5d",
				 stimDone[1][0], stimDone[1][1], stimDone[1][2], stimDone[1][3], 
				 stimDone[1][4], stimDone[1][5], stimDone[1][6], stimDone[1][7]); */
			}
			[self updateTrial:YES];
			break;
		case kEOTFailed:
			[self updateTrial:NO];
			break;
		case kEOTBroke:
			if (brokeDuringStim) {
				expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANBreakPunishMSKey]];
			}
			break;
		case kEOTWrong:
		default:
			break;
	}
	if (eotCode != kEOTCorrect && [[task defaults] boolForKey:MTANDoSoundsKey]) {
		[[NSSound soundNamed:kNotCorrectSound] play];
	}
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"extendedEOT" withData:(void *)&extendedEotCode];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[digitalOut outputEvent:kPlexonTrialEnd withData:0xFFFF]; 
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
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
		return [[task stateSystem] stateNamed:@"Idle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"Intertrial"];
	}
	else {
		return nil;
	}
}

- (void)updateTrial:(BOOL)correct;
{
	long state = trial.attendState;
	QuestResults qResults;
	
	if (!trial.catchTrial) {
		QuestUpdate(q, state, trial.targetDirectionChangesDeg[state], correct);
		q->thresholdEstimate[state] = QuestMean(q, state);
		NSLog(@"Tested %.2f(%@); threshold %.1f +/- %.2f (n = %d)", trial.targetDirectionChangesDeg[state],	
			  (correct) ? @"Correct" : @"Wrong", q->thresholdEstimate[state], q, (q->qConds[state]), 
			  q->qConds[state]->trialsTotal);
		qResults.trials = q->qConds[state]->trialsTotal;
		qResults.threshold = q->thresholdEstimate[state];
		qResults.confidenceInterval = q_error(q->qConds[state]);
		[[task dataDoc] putEvent:@"questResults" withData:(void *)&qResults];
	}
}

@end
