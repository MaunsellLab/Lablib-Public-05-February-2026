//
//  HAEndtrialState.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAEndtrialState.h"
#import "UtilityFunctions.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation HAEndtrialState

- (long)juiceMS;
{
	long juiceMS;
	
	juiceMS = [[task defaults] integerForKey:HARewardMSKey];
	return juiceMS;
}

- (void)stateAction {

	long trialCertify, value;
//	short index;
	//short validMapStimsOneTrial, indexAzi, indexEle;
	
    [stimuli setFixSpot:NO];
	[stimuli erase];
	
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task dataDoc] putEvent:@"trialEndTime"];
	[digitalOut outputEvent:kDigitOutTrialEndEvent withData:eotCode];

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
//		NSLog(@"validImageStimsOneTrial %d", [stimuli validImageStimCount]);
		
		if ([[task defaults] boolForKey:HADoSoundsKey]) {
			[[NSSound soundNamed:kCorrectSound] play];
		}
		//if (trialCertify == nil) {
		//	for (index = 0; index < [stimuli validImageStimCount]; index++) {
				[trialBlock countCurrentTrial:YES];
		//	}
		//}
		break;
	case kEOTWrong:
		[stimuli recoverImageDoneTable];
//		[stimuli recoverTargetDoneTable];
		//if (trialCertify == nil) {
			[trialBlock countCurrentTrial:NO];
		//}
		if ([[task defaults] boolForKey:HADoSoundsKey]) {
			//[[NSSound soundNamed:kNotCorrectSound] play];
			[[NSSound soundNamed:kWrongSound] play];
		}
		break;
	case kEOTBroke:
		[stimuli recoverImageDoneTable];
//		[stimuli recoverTargetDoneTable];
		if (brokeDuringStim) {
			expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:HABreakPunishMSKey]];
		}
		// Fall through
	default:
		[stimuli recoverImageDoneTable];
//		[stimuli recoverTargetDoneTable];
		if ([[task defaults] boolForKey:HADoSoundsKey] && eotCode != kEOTQuit) {
			//[[NSSound soundNamed:kNotCorrectSound] play];
			[[NSSound soundNamed:kFailedSound] play];
		}
		break;
	}
	value = [trialBlock trialsDoneCurrentBlock];
	[[task dataDoc] putEvent:@"blockTrialsDone" withData:(void *)&value];
	value = [trialBlock blocksDone];
	[[task dataDoc] putEvent:@"blocksDone" withData:(void *)&value];
	NSLog(@"blocksDone %d", value);
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	//[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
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

- (void)reset {
	
}

@end
