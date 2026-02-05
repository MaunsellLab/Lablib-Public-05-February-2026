//
//  MSPPEndtrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MSPPEndtrialState

- (long)juiceMS;
{
	long juiceMS, interval, maxIndex, max0Index, max1Index, stimIndex, /*locBiasIndex,*/ rewardSteps;
	float minRewardMS, maxRewardMS, rewardStepMS, sqrtFactor, factor;
	float stim0Total, stim1Total, stim0Correct, stim1Correct, stim0Fraction, stim1Fraction;
	double fractions[kIntervals];

	stimIndex = trial.dominantIndex;
	juiceMS = [[task defaults] integerForKey:MSPPRewardMSKey];

// Jitter the time by the specified jitter

	juiceMS += juiceMS * ((rand() % 20000) - 10000.0) / 10000.0 * 
					[[task defaults] integerForKey:MSPPRewardJitterPCKey] / 100.0;
// Get the maximum index for both stimulus sites
	
	switch (stimType) {
		case kVisualStimulus:
			max0Index = [[task defaults] integerForKey:MSPP0ContrastsKey];
			max1Index = [[task defaults] integerForKey:MSPP1ContrastsKey];
			break;
		case kElectricalStimulus:
			max0Index = [[task defaults] integerForKey:MSPP0CurrentsKey];
			max1Index = [[task defaults] integerForKey:MSPP1CurrentsKey];
			break;
	}
	maxIndex = MAX(max0Index, max1Index);
	rewardSteps = max0Index + max1Index - 2;

// Adjust the reward based on the intensity of the stimulus	
	
	if ([trialBlock trialsPerBlock] > 1) {
		sqrtFactor = sqrt([[task defaults] floatForKey:MSPPRewardFactorKey]);
		minRewardMS = juiceMS / sqrtFactor;
		maxRewardMS = juiceMS * sqrtFactor;
		rewardStepMS = (maxRewardMS - minRewardMS) / (maxIndex - 1);
		juiceMS = minRewardMS + rewardStepMS * ((maxIndex - 1) - trial.dominantIndex);
	}

// Adjust the reward based side bias using performance at the highest intensity.  
/*	
	if ([trialBlock trialsPerBlock] > 1) {
		stim0Correct = stim0Total = stim1Correct = stim1Total = 0.0;
		for (interval = 0; interval < kIntervals; interval++) {
			stim0Correct += stimulusCorrects[interval][max0Index - 1][0];
			stim0Total += stimulusTotals[interval][max0Index - 1][0];
			stim1Correct += stimulusCorrects[interval][0][max1Index - 1];
			stim1Total += stimulusTotals[interval][0][max1Index - 1];
		}
		if (stim0Total >= kMinTrials && stim1Total >= kMinTrials) {
			stim0Fraction = MAX(0.0, ((stim0Correct / stim0Total) - 0.5) * 2.0);
			stim1Fraction = MAX(0.0, ((stim1Correct / stim1Total) - 0.5) * 2.0);
			factor = [[task defaults] floatForKey:MSPPStimLocBiasFactorKey];
//			factor *= fabs(stim0Fraction - stim1Fraction);
			factor = 1.0 + (factor - 1.0) * fabs(stim0Fraction - stim1Fraction);
			NSLog(@"----------------------");
//			if (factor > 0) {
//				minRewardMS = juiceMS / sqrt(factor);
			NSLog(@"Fractions %.2f %.2f", stim0Fraction, stim1Fraction);
			NSLog(@"Corrected Factor %.2f", factor);
			locBiasIndex = (stim0Fraction >= stim1Fraction) ?
					max0Index - 1 - (trial.stimulusIndex0 - trial.stimulusIndex1) :
					max1Index - 1 + (trial.stimulusIndex0 - trial.stimulusIndex1);
			juiceMS *= exp((log(1.0 / sqrt(factor)) + locBiasIndex * (log(factor) / rewardSteps)));
			NSLog(@"Indice %d  %d (locIndex %d), Reward %d\n", trial.stimulusIndex0, trial.stimulusIndex1, locBiasIndex, juiceMS);
//			}
		}
	}
*/
	float juice_delta, juice_max_delta;
	
	//Kaushik's attempt
	// Adjust the reward based side bias using performance at the highest intensity.  
	if ([trialBlock trialsPerBlock] > 1) {
		stim0Correct = stim0Total = stim1Correct = stim1Total = 0.0;
		for (interval = 0; interval < kIntervals; interval++) {
			stim0Correct += stimulusCorrects[interval][max0Index - 1][0];
			stim0Total += stimulusTotals[interval][max0Index - 1][0];
			stim1Correct += stimulusCorrects[interval][0][max1Index - 1];
			stim1Total += stimulusTotals[interval][0][max1Index - 1];
		}
		if (stim0Total >= kMinTrials && stim1Total >= kMinTrials) {
			//stimfraction is a number between 0.0 and 1.0
			stim0Fraction = MAX(0.0, ((stim0Correct / stim0Total) - 0.5) * 2.0);
			stim1Fraction = MAX(0.0, ((stim1Correct / stim1Total) - 0.5) * 2.0);
			//factor is treated as a percentage of the juice 
			factor = [[task defaults] floatForKey:MSPPStimLocBiasFactorKey];
			if(factor < 0.0) factor = 0.0;
			if(factor > 100.0) factor = 100.0;
			factor /= 100.0;
			//the maximum change allowed
			juice_max_delta = juiceMS * factor * (stim1Fraction - stim0Fraction);
			float n0 = trial.stimulusIndex0,   n1 = trial.stimulusIndex1,
				  N0 = max0Index,        N1 = max1Index ;
			juice_delta = juice_max_delta * (n0/N0 - n1/N1);
			float original_juiceMS = juiceMS ;
			juiceMS += juice_delta;
			NSLog(@"----------------------");
			NSLog(@"Fractions %.2f %.2f", stim0Fraction, stim1Fraction);
			NSLog(@"Stim loc %.2f %.2f", n0, n1);			
			NSLog(@"Max Delta %.2f, Delta %.2f", juice_max_delta, juice_delta);
			NSLog(@"Original juice %.1f, Corrected juice %d", original_juiceMS, juiceMS);			
		}
	}
	
	
	
// Adjust the reward based on position bias of the subject

	if (MIN(intervalTotals[kFirstInterval][stimIndex], intervalTotals[kSecondInterval][stimIndex]) >= kMinTrials) {
		for (interval = 0; interval < kIntervals; interval++) {
			fractions[interval] = 
				intervalCorrects[interval][stimIndex] / (double)intervalTotals[interval][stimIndex];
		}
		if (trial.stimulusInterval == 0) {
			juiceMS = (1.0 - fractions[kFirstInterval] + fractions[kSecondInterval]) * juiceMS;
		}
		else {
			juiceMS = (1.0 + fractions[kFirstInterval] - fractions[kSecondInterval]) * juiceMS;
		}
	}
	return MAX(juiceMS, kMinRewardMS);
}

- (void)stateAction {

	long trialCertify, value;
	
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
	if (selectedInterval != kNoInterval) {
		if (selectedInterval == kNoIntervalSelected) {
			eotCode = kEOTFailed;
		}
		else {
			eotCode = (selectedInterval == trial.stimulusInterval) ? kEOTCorrect : kEOTWrong;
		}
	}
	switch (eotCode) {
	case kEOTCorrect:
			intervalCorrects[trial.stimulusInterval][trial.dominantIndex]++;
			intervalTotals[trial.stimulusInterval][trial.dominantIndex]++;
			stimulusCorrects[trial.stimulusInterval][trial.stimulusIndex0][trial.stimulusIndex1]++;
			stimulusTotals[trial.stimulusInterval][trial.stimulusIndex0][trial.stimulusIndex1]++;
//			NSLog(@"Increment total %d %d %d", trial.stimulusInterval, trial.stimulusIndex0, trial.stimulusIndex1);
		[task performSelector:@selector(doJuice:) withObject:self];
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:YES];
		}
		break;
	case kEOTWrong:
		intervalTotals[trial.stimulusInterval][trial.dominantIndex]++;
		stimulusTotals[trial.stimulusInterval][trial.stimulusIndex0][trial.stimulusIndex1]++;
//		NSLog(@"Increment total %d %d %d", trial.stimulusInterval, trial.stimulusIndex0, trial.stimulusIndex1);
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:NO];
		}
		if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	case kEOTBroke:
//		if (stateSystem->brokeDuringStim) {
			if (![task writingDataFile] && [[task defaults] boolForKey:MSPPCountBreakKey]) {
				[trialBlock countCurrentTrial:YES];
			}
			if ([[task defaults] boolForKey:MSPPBlankScreenKey]) {
				[stimuli blackScreen];
			}
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MSPPBreakPunishMSKey]];
//		}
		// Fall through
	default:
		if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}
	value = [trialBlock trialsDoneCurrentBlock];
	[[task dataDoc] putEvent:@"blockTrialsDone" withData:(void *)&value];
	value = [trialBlock blocksDone];
	[[task dataDoc] putEvent:@"blocksDone" withData:(void *)&value];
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
	long interval, level0, level1;
	
	for (interval = 0; interval < kIntervals; interval++) {
		for (level0 = 0; level0 < kMaxLevels; level0++) {
			intervalCorrects[interval][level0] = intervalTotals[interval][level0] = 0.0;
			for (level1 = 0; level1 < kMaxLevels; level1++) {
				stimulusCorrects[interval][level0][level1] = stimulusTotals[interval][level0][level1] = 0.0;
			}
		}
	}
}

@end
