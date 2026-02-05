//
//  MREndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MREndtrialState.h"
#import "UtilityFunctions.h"
//MRC 12/10/07
#import "MRDigitalOut.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation MREndtrialState

- (long)juiceMS;
{
	return [[task defaults] integerForKey:MRRewardMSKey];
}

- (void)stateAction {

	long trialCertify;
	long longValue = 0;
	long codeTranslation[kMyEOTTypes] = {kEOTCorrect, kEOTFailed, kEOTWrong, kEOTWrong, kEOTBroke, 
					kEOTIgnored, kEOTQuit};
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];

// Put our trial end code, then tranlate it into something that everyone else will understand.

	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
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
		if ([[task defaults] boolForKey:MRDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:YES];
		}
		break;
	case kEOTCorrect:
		[task performSelector:@selector(doJuice:) withObject:self];
//		NSLog(@"correct certify: %d", trialCertify);
		if (trialCertify == 0) {
			[trialBlock countCurrentTrial:YES];
		}
		break;
	case kEOTBroke:
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:MRBreakPunishMSKey]];
		}
		// Fall through
	case kEOTWrong:
	default:
		if ([[task defaults] boolForKey:MRDoSoundsKey]) {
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
	[stimTrainDevice outputEvent:0x0060 withData:eotCode];
	
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"MRIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"MRIntertrial"];
	}
	else {
		return nil;
	}
}

@end
