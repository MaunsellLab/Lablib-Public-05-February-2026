//
//  CUEndtrialState.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CUEndtrialState.h"
#import "CUUtilityFunctions.h"
#import "CUDigitalOut.h"

#define kMinRewardMS            10
#define kMinTrials              4
#define kSplitRewardDelayMS     250

@implementation CUEndtrialState

- (long)juiceMS;
{
	return trial.rewardMS;
}

- (void)stateAction {

	long trialCertify;
    long eotLLCode, rewardSplitPC;
	long longValue = 0;
	long codeTranslation[kMyEOTTypes] = {kEOTCorrect, kEOTFailed, kEOTWrong, kEOTWrong, kEOTBroke, 
					kEOTIgnored, kEOTQuit};
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];

// Put our trial end code, then tranlate it into something that everyone else will understand.

	[[task dataDoc] putEvent:@"myTrialEnd" withData:(void *)&eotCode];
	eotLLCode = codeTranslation[eotCode];
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

	expireTime = [LLSystemUtil timeFromNow:0];		// no delay, except for breaks (below)

	trialCertify = 0;
	if (![[stimuli monitor] success]) {
		trialCertify |= (0x1 << kCertifyVideoBit);
	}
    [[stimuli monitor] reset];                      // reset, because stimuli won't be called if next trial's ignored
	
    switch (eotLLCode) {
	case kEOTFailed:
        if (trial.catchTrial) {                            // no split rewards on catch trials
			[task performSelector:@selector(doJuice:) withObject:self];
            [rewardAverage addValue:trial.rewardMS];     // keep a record of earned rewards
		}
		else {
			if ([[task defaults] boolForKey:CUDoSoundsKey]) {
				[[NSSound soundNamed:kNotCorrectSound] play];
			}
			if (trialCertify == 0L && !trial.instructTrial) {
                if (trial.attendLoc < kCueBoth) {       // cued to left or right
                    if (trial.validTrial) {
                        blockStatus.validRepsDone[trial.changeIndex]++;
                    }
                    else {
                        blockStatus.invalidRepsDone[trial.changeIndex]++;
                    }
                }
                else {                                 // uncued: left counted valid; right invalid
                    if (trial.correctLoc == 0) {
                        blockStatus.validRepsDone[trial.changeIndex]++;
                    }
                    else {
                        blockStatus.invalidRepsDone[trial.changeIndex]++;
                    }
                }
			}
		}
		break;
	case kEOTCorrect:
        rewardSplitPC = [[task defaults] integerForKey:CURewardSplitPCKey];
        if (!trial.instructTrial && !trial.catchTrial && trial.validTrial && 
                                                    rewardSplitPC > 0 && (rand() % 100) < rewardSplitPC) {
            [rewardAverage addValue:trial.rewardMS];     // keep a record of earned rewards
            trial.rewardMS /= 2;                        // give reward in two halves
            [task performSelector:@selector(doJuice:) withObject:self];
            [scheduler schedule:@selector(doJuice:) toTarget:task withObject:self 
                                                        delayMS:trial.rewardMS + kSplitRewardDelayMS];
            expireTime = [LLSystemUtil timeFromNow:kSplitRewardDelayMS];		
        }
        else {
            [task performSelector:@selector(doJuice:) withObject:self];     // ordinary reward
            [rewardAverage addValue:trial.rewardMS];     // keep a record of earned rewards
        }
		if (trialCertify == 0L && !trial.catchTrial) {
			if (trial.instructTrial) {
				blockStatus.instructDone++;
			}
			else if (trial.attendLoc < kCueBoth) {       // cued to left or right
				if (trial.validTrial) {
					blockStatus.validRepsDone[trial.changeIndex]++;
				}
				else {
					blockStatus.invalidRepsDone[trial.changeIndex]++;
				}
			}
            else {                                      // uncued: left counted valid; right invalid
                if (trial.correctLoc == 0) {
					blockStatus.validRepsDone[trial.changeIndex]++;
				}
				else {
					blockStatus.invalidRepsDone[trial.changeIndex]++;
				}
            }
		}
		break;
	case kEOTBroke:
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CUBreakPunishMSKey]];
		}
		// Fall through
	case kEOTWrong:
	default:
		if ([[task defaults] boolForKey:CUDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}	
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotLLCode];
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		reset();
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	[digitalOut outputEvent:kTrialEndCode withData:eotLLCode];
    previousTrialInstruct = trial.instructTrial;
    previousTrialInvalid = !trial.validTrial;
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"CUIdle"];
    }
	else if ([task mode] == kTaskEnding) {
		return [[task stateSystem] stateNamed:@"CUStop"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
//  else if ([LLSystemUtil timeIsPast:expireTime] && ([NSDate timeIntervalSinceReferenceDate] > trialEndTimeS)) {
		return [[task stateSystem] stateNamed:@"CUIntertrial"];
	}
	else {
		return nil;
	}
}

@end
