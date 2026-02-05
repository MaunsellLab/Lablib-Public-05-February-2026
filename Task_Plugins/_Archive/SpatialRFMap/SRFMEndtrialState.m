//
//  SRFMEndtrialState.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMEndtrialState.h"

@implementation SRFMEndtrialState

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (void)stateAction {

	long trialCertify, value;
	NSSound *juiceSound;
	
	[stimuliSRFM erase];
	value = 0;
	[[task dataDoc] putEvent:@"fixOff"];
	[digitalOut outputEvent:kPlexonVisualStimOff withData:0xFFFF]; 
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

	trialCertify = 0;
	switch (eotCode) {
	case kEOTCorrect:
		[[task dataController] digitalOutputBitsOff:kRewardBit];
		[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:Nil 
			delayMS:[[NSUserDefaults standardUserDefaults] integerForKey:SRFMRewardMSKey]];
		if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoSoundsKey]) {
			juiceSound = [NSSound soundNamed:kCorrectSound];
			if ([juiceSound isPlaying]) {   // won't play again if it's still playing
				[juiceSound stop];
			}
			[juiceSound play];			// play juice sound
		}
		[stimlistcontrol updateDoneTable];
		if ([stimlistcontrol blockCheck]){
			[stimlistcontrol countBlock];
			value = [stimlistcontrol getBlocksNum];
			[[task dataDoc] putEvent:@"blocksDone" withData:&value];
			if (value >= [[NSUserDefaults standardUserDefaults] integerForKey:SRFMBlocksNumKey]){
				[task setMode:kTaskIdle];
			}
		}
		break;
	case kEOTWrong:
	default:
		if ([[NSUserDefaults standardUserDefaults] boolForKey:SRFMDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		if ([stimlistcontrol blockCheck]){
			[stimlistcontrol recoverDoneTable];
		}

		break;
	}
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[digitalOut outputEvent:kPlexonTrialEnd withData:0xFFFF]; 
    [[task synthDataDevice] setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	if (resetFlag) {
		[[task dataDoc] putEvent:@"reset"];
		resetFlag = NO;
	}
}

- (NSString *)name {

    return @"SRFMEndtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"SRFMIdle"];
    }
	else {
		return [[task stateSystem] stateNamed:@"SRFMIntertrial"];
	}
}

@end
