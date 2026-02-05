//
//  CREndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CREndtrialState.h"
#import "CRDigitalOut.h"
#import "CRUtilities.h"

#define kMinRewardMS	10
#define kMinTrials		4

@implementation CREndtrialState

- (void)dealloc;
{
    [synth release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {
        synth = [[NSSpeechSynthesizer alloc] initWithVoice:nil];
        [synth setDelegate:self];
    }
    return self;
}

- (long)juiceMS;
{
	return trial.rewardMS;
}

- (void)stateAction {

	long trialCertify, myEOTCode;
	long longValue = 0;
	long codeTranslation[kMyEOTTypes] = {kEOTCorrect, kEOTFailed, kEOTWrong, kEOTWrong, kEOTBroke, 
					kEOTIgnored, kEOTQuit};
	
	[stimuli stopAllStimuli];
	[[task dataDoc] putEvent:@"stimulusOff" withData:&longValue];

// Put our trial end code, then tranlate it into something that everyone else will understand.

    myEOTCode = eotCode;
	eotCode = codeTranslation[eotCode];
	[[task dataDoc] putEvent:@"myTrialEnd" withData:(void *)&myEOTCode];
	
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
                if ([[task defaults] boolForKey:CRDoSoundsKey]) {
                    [[NSSound soundNamed:kNotCorrectSound] play];
                }
                if (trialCertify == 0L) {
                    if (trial.instructTrial) {
                        blockStatus.instructDone++;
                    }
                    else if (trial.primingTrial) {
                        if (trial.validTrial) {
                            blockStatus.validPrimingDone++;
                        }
                        else {
                            blockStatus.invalidPrimingDone++;
                        }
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
            }
            break;
        case kEOTCorrect:
            [task performSelector:@selector(doJuice:) withObject:self];
            if ([[task defaults] boolForKey:CRSpeakRewardKey]) {
                [synth startSpeakingString:[NSString stringWithFormat:@"%ld", [self juiceMS]]];
            }
            if (trialCertify == 0L && !trial.catchTrial) {
                if (trial.instructTrial) {
                    blockStatus.instructDone++;
                }
                else if (trial.primingTrial) {
                    if (trial.validTrial) {
                        blockStatus.validPrimingDone++;
                    }
                    else {
                        blockStatus.invalidPrimingDone++;
                    }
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
                expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRBreakPunishMSKey]];
            }
            // Fall through
        case kEOTWrong:
        default:
            if ([[task defaults] boolForKey:CRDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
	}
    
    // Do punishments for false alarms (time or stimulus) and misses (only time-outs)
    
    if (myEOTCode == kMyEOTEarlyToValid) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRValidFATimePunishMSKey]];
        [stimuli startFAPunishStim:[[task defaults] integerForKey:CRValidFAStimPunishMSKey]];
    }
    else if (myEOTCode == kMyEOTEarlyToInvalid) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRInvalidFATimePunishMSKey]];
        [stimuli startFAPunishStim:[[task defaults] integerForKey:CRInvalidFAStimPunishMSKey]];
    }
    // valid miss time-out
    else if (myEOTCode == kMyEOTMissed && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRValidMissTimePunishMSKey]];
    }
    // invalid miss time-out
    else if (myEOTCode == kMyEOTMissed && ~trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:CRInvalidMissTimePunishMSKey]];
    }
        
        
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:[CRUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		[CRUtilities reset];
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	[digitalOut outputEvent:0x0060 withData:eotCode];
	
}

- (NSString *)name;
{
    return @"Endtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        if ([synth isSpeaking]) {
            [synth stopSpeaking];
        }
		return [[task stateSystem] stateNamed:@"CRIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime] && ![synth isSpeaking] && ![stimuli punishStimOn]) {
		return [[task stateSystem] stateNamed:@"CRIntertrial"];
	}
	else {
		return nil;
	}
}

@end
