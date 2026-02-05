//
//  DCEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation DCEndtrialState

- (long)juiceMS;
{
	return [[task defaults] integerForKey:DCRewardMSKey];
}

- (void)stateAction {

	long trialCertify;
//	long longValue;
	
	[stimuli stopAllStimuli];

// longValue is not assigned.  What's the purpose of this?
//	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];
	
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
		if (trial.catchTrial == YES){
			[task performSelector:@selector(doJuice:) withObject:self];
		}
		else {
			if ([[task defaults] boolForKey:DCDoSoundsKey]) {
				[[NSSound soundNamed:kNotCorrectSound] play];
			}
			if (trialCertify == 0)
				blockStatus.repetitionsDone[trial.targetDirChangeIndex]++;
		}
		break;
	case kEOTCorrect:
		[task performSelector:@selector(doJuice:) withObject:self];
		NSLog(@"correct certify: %ld", trialCertify);
		if (trialCertify == 0) {
			if (trial.catchTrial == NO)
				blockStatus.repetitionsDone[trial.targetDirChangeIndex]++;
		}
		
		break;
	case kEOTBroke:
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:DCBreakPunishMSKey]];
		}
		// Fall through
	case kEOTWrong:
	default:
		if ([[task defaults] boolForKey:DCDoSoundsKey]) {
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
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"DCIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"DCIntertrial"];
	}
	else {
		return nil;
	}
}

@end
