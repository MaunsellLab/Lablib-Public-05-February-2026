//
//  MTANBEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MTANBEndtrialState

- (long)juiceMS;
{
//	long juiceMS, meanJuiceMS, stimulusPeriodMS, minTargetMS, maxTargetMS, targetMS;
//	long rewardMinMS, rewardMaxMS;

	return trial.rewardMS;
	
/*	if (![[task defaults] boolForKey:MTANBDoVarRewardsKey]) {					// fixed reward
		juiceMS = [[task defaults] integerForKey:MTANBRewardMSKey];
	}
	else {																		// variable reward
		stimulusPeriodMS = [[task defaults] integerForKey:MTANBStimDurationMSKey] + 
									[[task defaults] integerForKey:MTANBInterstimMSKey];
		minTargetMS = stimulusPeriodMS;											// earliest target (2nd stim)
		maxTargetMS = [[task defaults] integerForKey:MTANBMaxTargetMSKey];		// latest target (max time)
		if (minTargetMS >= maxTargetMS) {
			juiceMS = [[task defaults] integerForKey:MTANBRewardMSKey];			// can't be variable, go fixed
			meanJuiceMS = [[task defaults] integerForKey:MTANBRewardMSKey];
		}
		else {
			rewardMinMS = [[task defaults] integerForKey:MTANBVarRewardMinMSKey];	// min reward
			rewardMaxMS = [[task defaults] integerForKey:MTANBVarRewardMaxMSKey];	// max reward
			if (trial.catchTrial) {
				juiceMS = rewardMaxMS;
			}
			else {
				targetMS = stimulusPeriodMS * trial.targetIndices[trial.attendLoc];
				targetMS = MAX(minTargetMS, MIN(maxTargetMS, targetMS));
				juiceMS = rewardMinMS + (rewardMaxMS - rewardMinMS) * 
													(targetMS - minTargetMS) / (maxTargetMS - minTargetMS);
			}
			meanJuiceMS = (rewardMaxMS + rewardMinMS) / 2.0;
		}
		juiceMS = MAX(rewardMinMS, MIN(rewardMaxMS, juiceMS));					// clip to range
		[[task defaults] setInteger:meanJuiceMS forKey:MTANBVarRewardMeanKey];	// report the mean juice
	
		NSLog(@"trial.targetIndices[trial.attendLoc] %d", trial.targetIndices[trial.attendLoc]);
		NSLog(@"targetMS %d, juiceMS %d", targetMS, juiceMS);
	}	
	return juiceMS; */
}

//			meanRateHz = 1000.0 / (stimulusMS + interstimMS);
//			tau = [[task defaults] floatForKey:MTANBVarRewardTCMSKey];
//			trialDuration = trial.numStim * 1000.0 / meanRateHz;
//			tempVar = rewardMinMS - ((rewardMinMS - rewardMaxMS) / (exp(minT/tau) - exp(maxT/tau))) * exp(minT/tau);
//			juiceMS = ((rewardMinMS - rewardMaxMS)/(exp(minT/tau) - exp(maxT/tau))) * exp(trialDuration/tau) + tempVar;
//			meanJuice = (rewardMaxMS - rewardMinMS) * tau / (maxT - minT) + tempVar;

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
            [rewardAverage addValue:[self juiceMS]];            // keep a record of earned rewards
			if (trial.instructTrial) {
				blockStatus.instructsDone++;
			}
			if (trialCertify == 0) {
				
                [stimuli tallyStimuli];                         // ??? Tally on catch trials
                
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
/*			if (brokeDuringStim) {
				expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANBBreakPunishMSKey]];
			}
			break; */
		case kEOTWrong:
		default:
			break;
	}
	if (extendedEotCode == kEOTEarly) {
		expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MTANBBreakPunishMSKey]];
	}

	if (eotCode != kEOTCorrect && [[task defaults] boolForKey:MTANBDoSoundsKey]) {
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
		QuestUpdate(q[state], 0, trial.targetDirectionChangesDeg[trial.attendLoc], correct);
		q[state]->thresholdEstimate[0] = QuestMean(q[state], 0);
		NSLog(@"Tested %.2f (%@); threshold %.1f +/- %.2f (n = %d)", trial.targetDirectionChangesDeg[state],	
			  ((correct) ? @"Correct" : @"Wrong"), q[state]->thresholdEstimate[0], q_error(q[state]->qConds[0]),
			  q[state]->qConds[0]->trialsTotal);
		qResults.trials = q[state]->qConds[0]->trialsTotal;
		qResults.threshold = q[state]->thresholdEstimate[0];
		qResults.confidenceInterval = q_error(q[state]->qConds[0]);
		[[task dataDoc] putEvent:@"questResults" withData:(void *)&qResults];
	}
}

@end
