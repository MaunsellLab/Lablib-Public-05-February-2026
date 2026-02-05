//
//  ARFEndtrialState.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFEndtrialState.h"
#import "ARFDigitalOut.h"
#import "ARF.h"
#import "ARFUtilities.h"

@implementation ARFEndtrialState

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (void)stateAction {

	long trialCertify;
	NSSound *juiceSound;
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"fixOff"];
	
// The computer may have failed to create the display correctly.  We check that now
// If the computer failed, the monkey will still get rewarded for correct trial,
// but the trial will be done over.  Other computer checks can be added here.

	trialCertify = 0;
	switch (eotCode) {
	case kEOTCorrect:
		[[task dataController] digitalOutputBitsOff:kRewardBit];
        [[task dataDoc] putEvent:@"juiceOn"];
        [digitalOut outputEvent:kJuiceOnDigitOutCode withData:(kJuiceOnDigitOutCode+1)]; //JuiceOn event
            
		[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:Nil 
			delayMS:[[NSUserDefaults standardUserDefaults] integerForKey:ARFRewardMSKey]];
		if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
			juiceSound = [NSSound soundNamed:kCorrectSound];
			if ([juiceSound isPlaying]) {   // won't play again if it's still playing
				[juiceSound stop];
			}
			[juiceSound play];			// play juice sound
		}
            if (trialCertify == 0L) {
                blockStatus.repsDone++;
                blockStatus.repsRemaining--;
            }
		break;
	case kEOTWrong:
	default:
		if ([[NSUserDefaults standardUserDefaults] boolForKey:ARFDoSoundsKey]) {
			[[NSSound soundNamed:kNotCorrectSound] play];
		}
		break;
	}
    
    // output event
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
    [[task dataDoc] putEvent:@"trial" withData:(void *)&trial];
    
    //[[task synthDataDevice] setSpikeRateHz:[ARFUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
	[[task synthDataDevice] setSpikeRateHz:2.5 atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];

    if (resetFlag) {
        [ARFUtilities reset];
        resetFlag = NO;
    }
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
    }
    
    //trial.toneDuration = 100*(1 + [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneDurationMSKey]);
    //trial.toneIntensity = [[NSUserDefaults standardUserDefaults] integerForKey:ARFToneIntensityKey];
    
    [digitalOut outputEvent:kTrialEndDigitOutCode withData:eotCode];
}

- (NSString *)name {

    return @"ARFEndtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
		return [[task stateSystem] stateNamed:@"ARFIdle"];
    }
	else {
		return [[task stateSystem] stateNamed:@"ARFIntertrial"];
	}
}

@end
