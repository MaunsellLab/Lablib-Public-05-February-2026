//
//  CPEndtrialState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPEndtrialState.h"
#import "CPUtilities.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation CPEndtrialState

- (long)juiceMS;
{
	return trial.rewardMS;
}

- (void)stateAction {

	long trialCertify;
    BOOL distrTrial;
	[stimuli stopAllStimuli];
	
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
//			[self updateTrial:YES];
			break;
		case kEOTWrong:
//			[self updateTrial:NO];
			break;
		case kEOTBroke:
			break;
		case kEOTFailed:
		default:
			break;
	}
    
    if (trialCertify == 0L && !trial.instructTrial &&
                            (eotCode == kEOTCorrect || eotCode == kEOTWrong || eotCode == kEOTFailed)) {
        if (trial.relevantSide == trial.probeSide) {
            blockStatus.validRepsDone[trial.changeIndex]++;
        }
        else {
            blockStatus.invalidRepsDone[trial.changeIndex]++;
        }
    }

    if (extendedEotCode == kEOTWrong || extendedEotCode == kEOTWrongSide) {
		expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CPBreakPunishMSKey]];
    }
    
    // Get percentage of correctly performed (non-)distractor trials
    
    distrTrial = NO;
    if (!trial.instructTrial && extendedEotCode != kEOTBroke && extendedEotCode != kEOTIgnored) {
//        for (loc = 0; loc < kStimLocs; loc++) {
//            if (loc != trial.attendLoc && trial.targetIndices[loc] <= trial.targetIndices[trial.attendLoc]) {
//                numDistrTrials++;
//                if (extendedEotCode == kEOTCorrect) {
//                    numCorrectDistrTrials++;
//                    NSLog(@"Proportion correct distractor trials = %f",(float)numCorrectDistrTrials/numDistrTrials);
//                    if (numNonDistrTrials > 0) {
//                        NSLog(@"Proportion correct non-distractor trials = %f",(float)numCorrectNonDistrTrials/numNonDistrTrials);
//                    }
//                }
//                distrTrial = YES;
//                break;
//            }
//        }
    }
    
	if (eotCode != kEOTCorrect && [[task defaults] boolForKey:CPDoSoundsKey]) {
		[[NSSound soundNamed:kNotCorrectSound] play];
	}
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"extendedEOT" withData:(void *)&extendedEotCode];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[digitalOut outputEvent:kTrialEndCode withData:0x0];
	[[task synthDataDevice] setSpikeRateHz:5.0 atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		[CPUtilities reset];
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
    previousTrialInstruct = trial.instructTrial;
    previousTrialInvalid = (trial.probeSide != trial.relevantSide);
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        [stimuli erase];
		return [[task stateSystem] stateNamed:@"Idle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
        [stimuli erase];
		return [[task stateSystem] stateNamed:@"Intertrial"];
	}
	else {
		return nil;
	}
}

@end
