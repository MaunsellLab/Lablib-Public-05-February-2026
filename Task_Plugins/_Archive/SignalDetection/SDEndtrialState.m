//
//  SDEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDEndtrialState.h"
#import "SDDigitalOut.h"
#import "SDUtilities.h"

#define kMinRewardMS	10
#define kMinTrials		4
#define kInterRewardS   0.75

@implementation SDEndtrialState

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
    // Temporary**
    
        switch (eotCode) {
            case kEOTCorrect:
                 if (trial.validTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:((trial.matchTrial) ?
                                                                SDRewardValidCRMSKey : SDRewardValidHitMSKey)];
                 }
                 else {
                    trial.rewardMS = [[task defaults] integerForKey:((trial.matchTrial) ?
                                                             SDRewardInvalidCRMSKey : SDRewardInvalidHitMSKey)];
                 }
                if (trial.correctLoc == 0) {
                   trial.rewardMS += round(trial.rewardMS*[[task defaults] integerForKey:SDLeftRewardPCKey]/100);
                 }
                break;
                
            case kEOTWrong:
                if (trial.validTrial && trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRewardValidFAMSKey];
                }
                else if (!trial.validTrial && trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRewardInvalidFAMSKey];
                }
                else
                    trial.rewardMS = 0;
                break;
                
            case kEOTFailed:
                if (trial.validTrial && !trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey: SDRewardValidMissMSKey];
                }
                else if (!trial.validTrial && !trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRewardInvalidMissMSKey];
                }
                else
                    trial.rewardMS = 0;
                break;
                default:
                trial.rewardMS = 0;
                break;
        }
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
    long trialsToBonus, hitReward, crReward, hitRewardNew, crRewardNew, rewardAdjustment;
    static long consecutiveCorrect = 0;
    float volumeMiss;
    float volumeFA;
    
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
    if (trialCertify == 0L && !trial.instructTrial && !trial.decoyTrial) {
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
    trialsToBonus = [[task defaults] floatForKey:SDTrialsToBonusKey];
    
    switch (eotCode) {
        case kEOTFailed:
            //if ([[task defaults] boolForKey:SDDoSoundsKey]) {
            //    [[NSSound soundNamed:kFailedSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kFailedSound] play];
            //}
            consecutiveCorrect = 0;
            trial.toBeRedone = NO;
            
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (!trial.matchTrial) {
                    if (trial.validTrial) {
                        hitReward = [[task defaults] integerForKey: SDRewardValidHitMSKey];
                        crReward = [[task defaults] integerForKey: SDRewardValidCRMSKey];
                     
                        rewardAdjustment = [[task defaults] integerForKey: SDValidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment)
                        {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger: hitRewardNew forKey: SDRewardValidHitMSKey];
                            [[task defaults] setInteger: crRewardNew forKey: SDRewardValidCRMSKey];
                        }
                        if (!trial.instructTrial) {
                            blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                    else {
                        hitReward = [[task defaults] integerForKey: SDRewardInvalidHitMSKey];
                        crReward = [[task defaults] integerForKey: SDRewardInvalidCRMSKey];
 
                        rewardAdjustment = [[task defaults] integerForKey: SDInvalidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment)
                        {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger: hitRewardNew forKey: SDRewardInvalidHitMSKey];
                            [[task defaults] setInteger: crRewardNew forKey: SDRewardInvalidCRMSKey];
                        }
                        if (!trial.instructTrial) {
                            blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }


                } else {
                    // if the match trial is not completed with a response to test2, the trial is shown again
                    if ([[task defaults] boolForKey:SDRedoIncompMatchKey]) {
                         trial.toBeRedone = YES;
                    }
                }
            }
            if ([[task defaults] boolForKey:SDDoSoundsKey]) {
                volumeMiss = 0.1 + log10f(1 + 0.013*hitReward);
                [[NSSound soundNamed:kFailedSound] setVolume:volumeMiss]; //setting volume for FA
                [[NSSound soundNamed:kFailedSound] play];
            }
            
            //Temporary
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            [task performSelector:@selector(doJuice:) withObject:self];
            break;
            
        case kEOTCorrect:
            trial.toBeRedone = NO;
            consecutiveCorrect++;
            numBonus = floor(consecutiveCorrect/trialsToBonus); // minimum is 0
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS] + numBonus*1000*kInterRewardS];
            [task performSelector:@selector(doJuice:) withObject:self];
            if (numBonus > 0) {
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES] forMode:NSDefaultRunLoopMode];
            }
            else {
                expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
                [task performSelector:@selector(doJuice:) withObject:self];
            }
            
            // speak Value
            if ([[task defaults] boolForKey:SDSpeakRewardKey]) {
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
        case kEOTWrong:
            trial.toBeRedone = NO;
            
            consecutiveCorrect = 0;
            //if ([[task defaults] boolForKey:SDDoSoundsKey]) {
            //    [[NSSound soundNamed:kNotCorrectSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kNotCorrectSound] play];
            //}

            
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (trial.validTrial) {
                    hitReward = [[task defaults] integerForKey: SDRewardValidHitMSKey];
                    crReward = [[task defaults] integerForKey: SDRewardValidCRMSKey];
                    rewardAdjustment = [[task defaults] integerForKey: SDValidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: SDRewardValidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: SDRewardValidCRMSKey];
                    }
                    if (!trial.instructTrial && [[task defaults] boolForKey:SDCountFAKay]) {
                        blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                    }
                }
                else {
                    hitReward = [[task defaults] integerForKey: SDRewardInvalidHitMSKey];
                    crReward = [[task defaults] integerForKey: SDRewardInvalidCRMSKey];
                    
                    rewardAdjustment = [[task defaults] integerForKey: SDInvalidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: SDRewardInvalidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: SDRewardInvalidCRMSKey];
                    }
                    if (!trial.instructTrial && [[task defaults] boolForKey:SDCountFAKay]) {
                        blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                    }
                }
            }
            if ([[task defaults] boolForKey:SDDoSoundsKey]) {
                 volumeFA = 0.1 + log10f(1 + 0.013*crReward);
                [[NSSound soundNamed:kNotCorrectSound] setVolume:volumeFA]; //setting volume for FA proprtional to crReward
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            //Temporary
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            [task performSelector:@selector(doJuice:) withObject:self];
           break;
            
       case kEOTBroke:
            if (tooFastBool) {
                consecutiveCorrect = 0;
                if ([[task defaults] boolForKey:SDRedoIncompMatchKey] && trial.matchTrial) {
                    trial.toBeRedone = YES;
                }
            }
            if (brokeDuringStim) {
                consecutiveCorrect = 0;
                expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDBreakPunishMSKey]];
            }
            // Fall through
        default:
            if ([[task defaults] boolForKey:SDDoSoundsKey]) {
                [[NSSound soundNamed:kBrokeSound] setVolume:0.4]; //setting volume
                [[NSSound soundNamed:kBrokeSound] play];
            }
            break;
	}
    
    // Do Rewards/time-out punishments for false alarms and misses
    if (SDResult == kFA && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDValidFAPunishMSKey]];
    }
    else if (SDResult == kFA && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDInvalidFAPunishMSKey]];
    }
    else if (SDResult == kMiss && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDValidMissPunishMSKey]];
    }
    else if (SDResult == kMiss && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDInvalidMissPunishMSKey]];
    }
    
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:[SDUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		[SDUtilities reset];
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	[digitalOut outputEvent:kTrialEndDigitOutCode withData:eotCode];
	
}

- (NSString *)name;
{
    return @"SDEndtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        if ([synth isSpeaking]) {
            [synth stopSpeaking];
        }
		return [[task stateSystem] stateNamed:@"SDIdle"];
    }
	else if ([LLSystemUtil timeIsPast:expireTime] && ![synth isSpeaking]) {
		return [[task stateSystem] stateNamed:@"SDIntertrial"];
	}
	else {
		return nil;
	}
}

@end
