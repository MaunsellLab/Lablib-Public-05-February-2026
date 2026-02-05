//
//  OCEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCEndtrialState.h"
#import "UtilityFunctions.h"
//MRC 12/10/07
#import "OCDigitalOut.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation OCEndtrialState

- (long)juiceMS;
{
	return [[task defaults] integerForKey:OCRewardMSKey];
}

- (void)stateAction {

	long trialCertify;
	long longValue = 0;
	long codeTranslation[kMyEOTTypes] = {kEOTCorrect, kEOTFailed, kEOTWrong, kEOTWrong, kEOTBroke, 
					kEOTIgnored, kEOTQuit};
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];

// Put our trial end code, then tranlate it into something that everyone else will understand.

	[[task dataDoc] putEvent:@"myTrialEnd" withData:(void *)&eotCode];
	eotCode = codeTranslation[eotCode];
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

	trialCertify = 0;
	if (![[stimuli monitor] success]) {
		trialCertify |= (0x1 << kCertifyVideoBit);
	}
	expireTime = [LLSystemUtil timeFromNow:0];					// no delay, except for breaks (below)
	switch (eotCode) {
	case kEOTFailed:
		if (trial.catchTrial == YES) {
			[task performSelector:@selector(doJuice:) withObject:self];
		}
		else {
			if ([[task defaults] boolForKey:OCDoSoundsKey]) {
				[[NSSound soundNamed:kNotCorrectSound] play];
			}
			if (trialCertify == 0L) {
				if (trial.instructTrial) {
					blockStatus.instructDone++;
				}
				else {
					blockStatus.validRepsDone[trial.orientationChangeIndex]++;
				}
			}
		}
		break;
	case kEOTCorrect:
		[task performSelector:@selector(doJuice:) withObject:self];
//		NSLog(@"correct certify: %d", trialCertify);
		if (trialCertify == 0L && !trial.catchTrial) {
			if (trial.instructTrial) {
				blockStatus.instructDone++;
			}
			else {
				if (trial.validTrial) {
					blockStatus.validRepsDone[trial.orientationChangeIndex]++;
				}
				else {
					blockStatus.invalidRepsDone[trial.orientationChangeIndex]++;
				}
			}
		}
		break;
	case kEOTBroke:
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:OCBreakPunishMSKey]];
		}
		// Fall through
	case kEOTWrong:
	default:
		if ([[task defaults] boolForKey:OCDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}	
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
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
	//MRC 12/10/07
	[digitalOut outputEvent:0x0060 withData:eotCode];
	
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"OCIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"OCIntertrial"];
	}
	else {
		return nil;
	}
}

@end
