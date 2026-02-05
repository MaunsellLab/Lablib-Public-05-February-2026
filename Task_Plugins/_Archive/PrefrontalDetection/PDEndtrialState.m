//
//  PDEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDEndtrialState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

#define kMinRewardMS	10
#define kMinTrials		4
#define kInterRewardS   0.75

@implementation PDEndtrialState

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

- (void)bonusReward:(NSTimer *) timer;
{
	[task performSelector:@selector(doJuice:) withObject:self];
    
    bonusTimerCount++;
    
    if (bonusTimerCount >= numBonus) {
        [timer invalidate];
    }
}

- (void)stateAction
{
	long trialCertify, SDResult, sampleIndex, testIndex;
    long trialsToBonus, hitReward, crReward, hitRewardNew, crRewardNew, rewardAdjustment, minReward;
    static long consecutiveCorrect = 0;
	
	[stimuli stopAllStimuli];
    
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
	trialCertify = 0L;
	if (![[stimuli monitor] success]) {
		trialCertify |= (0x1 << kCertifyVideoBit);
	}
    
	// Post the signal detection result
    SDResult = -1;
//    if (trialCertify == 0L && !trial.instructTrial && !trial.decoyTrial) { TZL 2015-05-12
    if (trialCertify == 0L) {
        switch (eotCode) {
            case kEOTCorrect:                                           // hit or correct rejection
                if (!trial.matchTrial) {    // non-match: this correct is a hit
                    SDResult = kHit;
                }
                else {                                                  // match: this trial is a correct rejection
                    SDResult = kCR;
               }
                break;
            case kEOTFailed:                                            // miss
                if (!trial.matchTrial) {    // we don't count misses on match trials
                    SDResult = kMiss;
                }
                break;
            case kEOTWrong:                                             // responded early (on a match trial)
                SDResult = kFA;
                break;
            default:                                                    // do nothing for breaks and ignores
                break;
        }
    }
    [[task dataDoc] putEvent:@"signalDetectResult" withData:&SDResult];
    
	expireTime = [LLSystemUtil timeFromNow:0];					// no delay, except for breaks (below)
    sampleIndex = trial.trialSide[trial.correctLoc].oriIndices[kSampleStim];
    testIndex = trial.trialSide[trial.correctLoc].oriIndices[kTest1Stim];
    trialsToBonus = [[task defaults] floatForKey:PDTrialsToBonusKey];
    
    switch (eotCode) {
        case kEOTFailed:
            consecutiveCorrect = 0;
            if ([[task defaults] boolForKey:PDDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            if (!trial.matchTrial) {
                redoIncomplete = NO;
                if (trial.validTrial) {
                    if (!trial.redoingError && !trial.decoyTrial) {
                        hitReward = [[task defaults] integerForKey: PDRewardValidHitMSKey];
                        crReward = [[task defaults] integerForKey: PDRewardValidCRMSKey];
                        rewardAdjustment = [[task defaults] integerForKey: PDValidRewardAdjustmentMSKey];
                        minReward = [[task defaults] integerForKey: PDMinRewardMSKey];
                        if ((crReward >= rewardAdjustment) && (crReward-rewardAdjustment >= minReward))
                        {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger: hitRewardNew forKey: PDRewardValidHitMSKey];
                            [[task defaults] setInteger: crRewardNew forKey: PDRewardValidCRMSKey];
                        }
                        if (!trial.instructTrial && trialCertify == 0L) {
                            blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                    if ([[task defaults] boolForKey:PDRedoValidErrorKey]) {
                        redoError = YES;
                    } else {
                        redoError= NO;
                    }
                } else {
                    if (!trial.redoingError && !trial.decoyTrial) {
                        hitReward = [[task defaults] integerForKey: PDRewardInvalidHitMSKey];
                        crReward = [[task defaults] integerForKey: PDRewardInvalidCRMSKey];
                        rewardAdjustment = [[task defaults] integerForKey: PDInvalidRewardAdjustmentMSKey];
                        minReward = [[task defaults] integerForKey: PDMinRewardMSKey];
                        if ((crReward >= rewardAdjustment) && (crReward-rewardAdjustment > minReward))
                        {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger: hitRewardNew forKey: PDRewardInvalidHitMSKey];
                            [[task defaults] setInteger: crRewardNew forKey: PDRewardInvalidCRMSKey];
                        }
                        if (!trial.instructTrial && trialCertify == 0L) {
                            blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                    if ([[task defaults] boolForKey:PDRedoInvalidErrorKey]) {
                        redoError = YES;
                    } else {
                        redoError = NO;
                    }
                }
            } else { // if trial.matchTrial
                incompleteCode = kMissedCR;
                if (trial.countMissedTest2) {
                    if (!trial.decoyTrial && !trial.instructTrial && trialCertify == 0L) {
                        if (trial.validTrial) {
                            blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        } else {
                            blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                    redoIncomplete = NO; // We don't ever redo an incomplete trial if we are counting a missed test 2 as CR
                } else {
                    if ([[task defaults] boolForKey:PDRedoIncompleteKey]) {
                        redoIncomplete = YES;
                    } else {
                        redoIncomplete = NO;
                    }
                }
            }
            break;
        case kEOTCorrect:
            redoError = NO;
            redoIncomplete = NO;
            
            consecutiveCorrect++;
            numBonus = floor(consecutiveCorrect/trialsToBonus); // minimum is 0
            
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS] + numBonus*1000*kInterRewardS];
            [task performSelector:@selector(doJuice:) withObject:self];
            if (numBonus > 0) {
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES] forMode:NPDefaultRunLoopMode];
            }
            else {
                expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
                [task performSelector:@selector(doJuice:) withObject:self];
            }
            // speak Value
            if ([[task defaults] boolForKey:PDSpeakRewardKey]) {
                [synth startSpeakingString:[NSString stringWithFormat:@"%ld", [self juiceMS]]];
            }
            // count trial
            if (trialCertify == 0L) {
                if (trial.instructTrial) {
                    if (trial.validTrial) {
                        blockStatus.validInstructDone++;
                    }
                    else {
                        blockStatus.invalidInstructDone++;
                    }
                }
                else if (trial.decoyTrial) {
                    if (trial.validTrial) {
                        blockStatus.validDecoyDone++;
                    }
                    else {
                        blockStatus.invalidDecoyDone++;
                    }
                }
                else
                    if (trial.validTrial) {
                        blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                    }
                    else {
                        blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                    }
            }
            break;
        // False alarm
        case kEOTWrong:
            consecutiveCorrect = 0;
            if ([[task defaults] boolForKey:PDDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            redoIncomplete = NO;
            if (trial.validTrial) {
                if (!trial.decoyTrial && !trial.redoingError) {
                    hitReward = [[task defaults] integerForKey: PDRewardValidHitMSKey];
                    crReward = [[task defaults] integerForKey: PDRewardValidCRMSKey];
                    rewardAdjustment = [[task defaults] integerForKey: PDValidRewardAdjustmentMSKey];
                    minReward = [[task defaults] integerForKey: PDMinRewardMSKey];
                    if ((hitReward >= rewardAdjustment) && (hitReward-rewardAdjustment >= minReward))
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: PDRewardValidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: PDRewardValidCRMSKey];
                    }
                    if (!trial.instructTrial && trialCertify == 0L) {
                        blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                    }
                }
                if ([[task defaults] boolForKey:PDRedoValidErrorKey]) {
                    redoError = YES;
                } else {
                    redoError = NO;
                }
            }
            else {
                if (!trial.decoyTrial && !trial.redoingError) {
                    hitReward = [[task defaults] integerForKey: PDRewardInvalidHitMSKey];
                    crReward = [[task defaults] integerForKey: PDRewardInvalidCRMSKey];
                    rewardAdjustment = [[task defaults] integerForKey: PDInvalidRewardAdjustmentMSKey];
                    minReward = [[task defaults] integerForKey: PDMinRewardMSKey];
                    if ((hitReward >= rewardAdjustment) && (hitReward-rewardAdjustment >= minReward))
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: PDRewardInvalidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: PDRewardInvalidCRMSKey];
                    }
                    if (!trial.instructTrial && trialCertify == 0L) {
                        blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                    }
                }
                if ([[task defaults] boolForKey:PDRedoInvalidErrorKey]) {
                    redoError = YES;
                } else {
                    redoError = NO;
                }
            }
           break;
       case kEOTBroke:
            if ([[task defaults] boolForKey:PDRedoIncompleteKey]) {
                redoIncomplete = YES;
            } else {
                redoIncomplete = NO;
            }
            if (incompleteCode == kTooFast) {
                consecutiveCorrect = 0;
            }
            if (brokeDuringStim) {
                consecutiveCorrect = 0;
                expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDBreakPunishMSKey]];
            }
            if (incompleteCode == kMisdirected) {
                redoIncomplete = YES;
            } else {
                redoIncomplete = NO;
            }
            // Fall through
        default:
            if ([[task defaults] boolForKey:PDDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
	}
    
    // Do time-out punishments for false alarms and misses
    if (SDResult == kFA && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDValidFAPunishMSKey]];
    }
    else if (SDResult == kFA && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDInvalidFAPunishMSKey]];
    }
    else if (SDResult == kMiss && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDValidMissPunishMSKey]];
    }
    else if (SDResult == kMiss && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:PDInvalidMissPunishMSKey]];
    }
    
    // Speak SDResult
    if ([[task defaults] boolForKey:PDSpeakSDResultKey]) {
        if (trial.validTrial) {
            switch (SDResult) {
                case kHit:
                    [synth startSpeakingString: @"Hit"];
                    break;
                case kMiss:
                    [synth startSpeakingString: @"Miss"];
                    break;
                case kCR:
                    [synth startSpeakingString: @"Reject"];
                    break;
                case kFA:
                    [synth startSpeakingString: @"False"];
                    break;
            }
        }
        else {
            switch (SDResult) {
                case kHit:
                    [synth startSpeakingString: @"H"];
                    break;
                case kMiss:
                    [synth startSpeakingString: @"Em"];
                    break;
                case kCR:
                    [synth startSpeakingString: @"CR"];
                    break;
                case kFA:
                    [synth startSpeakingString: @"Ef Eh"];
                    break;
            }
        }
    }
    
    [[task dataDoc] putEvent:@"incompleteCode" withData:&incompleteCode];
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:[PDUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		[PDUtilities reset];
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	[digitalOut outputEvent:kTrialEndDigitOutCode withData:eotCode];
}

- (NSString *)name;
{
    return @"PDEndtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        if ([synth isSpeaking]) {
            [synth stopSpeaking];
        }
		return [[task stateSystem] stateNamed:@"PDIdle"];
    }
	//else if ([LLSystemUtil timeIsPast:expireTime] && ![synth isSpeaking]) {
    else if ([LLSystemUtil timeIsPast:expireTime]) {
		return [[task stateSystem] stateNamed:@"PDIntertrial"];
	}
	else {
		return nil;
	}
}

@end
