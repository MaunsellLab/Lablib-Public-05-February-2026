//
//  MSSEndtrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MSSEndtrialState

- (long)juiceMS;
{
	long juiceMS, interval;
	double fractions[kIntervals];

	juiceMS = [[task defaults] integerForKey:MSSRewardMSKey];
	
// Jitter the reward 

	juiceMS += juiceMS * ((rand() % 20000) - 10000.0) / 10000.0 * 
				[[task defaults] integerForKey:MSSRewardJitterPCKey] / 100.0;
	
// Adjust the reward based on position bias of the subject

	if (MIN(intervalTotals[kFirst], intervalTotals[kSecond]) >= kMinTrials) {
		for (interval = 0; interval < kIntervals; interval++) {
			fractions[interval] = 
				intervalCorrects[interval] / (double)intervalTotals[interval];
		}
		if (trial.stimulusInterval == 0) {
			juiceMS = (1.0 - fractions[kFirst] + fractions[kSecond]) * juiceMS + kMinRewardMS;
		}
		else{
			juiceMS = (1.0 + fractions[kFirst] - fractions[kSecond]) * juiceMS + kMinRewardMS;
		}
	}
	return juiceMS;
}

- (void)stateAction;
{
	long trialCertify;
	
    [stimuli setFixSpot:NO];
    [stimuli setTargets:NO contrast0:0 contrast1:0];
	[stimuli erase];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&trial.stimulusIndex];
	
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
		break;
	case kEOTWrong:
		[self updateTrial:NO certificate:trialCertify];
		break;
	case kEOTBroke:
		if (brokeDuringStim) {
			expireTime = MAX(250, [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSSBreakPunishMSKey]]);
			if ([[task defaults] boolForKey:MSSBlankScreenKey]) {
				[stimuli blackScreen];
			}
		}
		// Fall through
	default:
		if ([[task defaults] boolForKey:MSSDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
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

- (void)reset;
{	
	long interval;
	
	for (interval = 0; interval < kIntervals; interval++) {
		intervalCorrects[interval] = intervalTotals[interval] = 0.0;
	}
}

- (void)updateTrial:(BOOL)correct certificate:(long)trialCertify;
{
	QuestResults qResults;
	
	intervalTotals[trial.stimulusInterval]++;
	if (correct) {
		intervalCorrects[trial.stimulusInterval]++;
		[task performSelector:@selector(doJuice:) withObject:self];
	}
	else if ([[task defaults] boolForKey:MSSDoSoundsKey]) {
		[[NSSound soundNamed:kNotCorrectSound] play];
	}
	if (trialCertify == 0) {
		QuestUpdate(q, kQUESTCondition, trial.stimulusValue, correct);
		q->thresholdEstimate[kQUESTCondition] = QuestMean(q, kQUESTCondition);
		NSLog(@"Tested %.2f(%@); threshold %.1f +/- %.2f (n = %d)", trial.stimulusValue,	
			(correct) ? @"Correct" : @"Wrong",
			q->thresholdEstimate[kQUESTCondition], 
			q_error(q->qConds[kQUESTCondition]), 
			q->qConds[kQUESTCondition]->trialsTotal);
		qResults.trials = q->qConds[kQUESTCondition]->trialsTotal;
		qResults.threshold = q->thresholdEstimate[kQUESTCondition];
		qResults.confidenceInterval = q_error(q->qConds[kQUESTCondition]);
		[[task dataDoc] putEvent:@"questResults" withData:(void *)&qResults];
	}
}
@end
