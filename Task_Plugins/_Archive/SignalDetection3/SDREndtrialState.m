//
//  SDREndtrialState.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDREndtrialState.h"
#import "SDRDigitalOut.h"
#import "SDRUtilities.h"

#define kMinRewardMS	10
#define kMinTrials		4
#define kInterRewardS   0.75

@implementation SDREndtrialState

- (void)dealloc;
{
    [synth release];
    [super dealloc];
}

- (void)dumpIndices;
{
    NSLog(@" ");
    NSLog(@"Endtrial: validRepsRemaining");
    NSLog(@"%4ld %4ld %4ld", blockStatus.validRepsRemaining[0][0], blockStatus.validRepsRemaining[0][1],
          blockStatus.validRepsRemaining[0][2]);
    NSLog(@"%4ld %4ld %4ld", blockStatus.validRepsRemaining[1][0], blockStatus.validRepsRemaining[1][1],
          blockStatus.validRepsRemaining[1][2]);
    NSLog(@"          invalidRepsRemaining");
    NSLog(@"%4ld %4ld %4ld", blockStatus.invalidRepsRemaining[0][0], blockStatus.invalidRepsRemaining[0][1],
          blockStatus.invalidRepsRemaining[0][2]);
    NSLog(@"%4ld %4ld %4ld", blockStatus.invalidRepsRemaining[1][0], blockStatus.invalidRepsRemaining[1][1],
          blockStatus.invalidRepsRemaining[1][2]);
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
                                                                SDRRewardValidCRMSKey : SDRRewardValidHitMSKey)];
                 }
                 else {
                    trial.rewardMS = [[task defaults] integerForKey:((trial.matchTrial) ?
                                                             SDRRewardInvalidCRMSKey : SDRRewardInvalidHitMSKey)];
                 }
                if (trial.correctLoc == 0) {
                   trial.rewardMS += round(trial.rewardMS*[[task defaults] integerForKey:SDRLeftRewardPCKey]/100);
                 }
                break;
                
            case kEOTWrong:
                if (trial.validTrial && trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRRewardValidFAMSKey];
                }
                else if (!trial.validTrial && trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRRewardInvalidFAMSKey];
                }
                else
                    trial.rewardMS = 0;
                break;
                
            case kEOTFailed:
                if (trial.validTrial && !trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey: SDRRewardValidMissMSKey];
                }
                else if (!trial.validTrial && !trial.matchTrial) {
                    trial.rewardMS = [[task defaults] integerForKey:SDRRewardInvalidMissMSKey];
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
	long trialCertify, SDRResult, sampleIndex, testIndex;
    long trialsToBonus, hitReward, missReward, crReward, faReward, hitRewardNew, crRewardNew, rewardAdjustment;
    static long consecutiveCorrect = 0;
    float volumeMiss, volumeWrongRW;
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
    SDRResult = -1;
    if (trialCertify == 0L && !trial.instructTrial && !trial.decoyTrial) {
        switch (eotCode) {
            case kEOTCorrect:                                           // hit or correct rejection
                if (!trial.matchTrial) {    // non-match: this correct is a hit
                    SDRResult = kHit;
                }
                else {                                                  // match: this trial is a correct rejection
                    SDRResult = kCR;
               }
                break;
            case kEOTFailed:                                            // miss
                if (!trial.matchTrial) {    // we don't count misses on match trials
                    SDRResult = kMiss;
                }
                break;
                
            case kEOTWrong:                                             // responded early (on a match trial)
                SDRResult = kFA;
                break;
            default:                                                    // do nothing for breaks and ignores
                break;
        }
    }
    [[task dataDoc] putEvent:@"signalDetectResult" withData:&SDRResult];
    
	expireTime = [LLSystemUtil timeFromNow:0];					// no delay, except for breaks (below)
    sampleIndex = trial.trialSide[trial.correctLoc].oriIndices[kSampleStim];
    testIndex = trial.trialSide[trial.correctLoc].oriIndices[kTest1Stim];
    trialsToBonus = [[task defaults] floatForKey:SDRTrialsToBonusKey];
    
    switch (eotCode) {
        case kEOTFailed:
            //if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
            //    [[NSSound soundNamed:kFailedSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kFailedSound] play];
            //}
            consecutiveCorrect = 0;
            trial.toBeRedone = NO;
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (!trial.matchTrial) {
                    if (trial.validTrial) {
                        hitReward = [[task defaults] integerForKey:SDRRewardValidHitMSKey];
                        crReward = [[task defaults] integerForKey:SDRRewardValidCRMSKey];
                        rewardAdjustment = [[task defaults] integerForKey: SDRValidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger:hitRewardNew forKey:SDRRewardValidHitMSKey];
                            [[task defaults] setInteger:crRewardNew forKey:SDRRewardValidCRMSKey];
                        }
                        if (!trial.instructTrial) {
                            blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                            [self dumpIndices];
                        }
                   
                    }
                    else {
                        hitReward = [[task defaults] integerForKey:SDRRewardInvalidHitMSKey];
                        crReward = [[task defaults] integerForKey:SDRRewardInvalidCRMSKey];
                        rewardAdjustment = [[task defaults] integerForKey:SDRInvalidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[task defaults] setInteger: hitRewardNew forKey: SDRRewardInvalidHitMSKey];
                            [[task defaults] setInteger: crRewardNew forKey: SDRRewardInvalidCRMSKey];
                        }
                        if (!trial.instructTrial) {
                            blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                            [self dumpIndices];
                        }
                    }
                }
                //Temporary
                //else if ([[task defaults] boolForKey:SDRRedoIncompMatchKey]) {
                //    trial.toBeRedone = YES;
                //}
            }
            if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
                volumeMiss = 0.1 + log10f(1 + 0.013 * hitReward);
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
            numBonus = floor(consecutiveCorrect / trialsToBonus); // minimum is 0
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS] + numBonus * 1000 * kInterRewardS];
            [task performSelector:@selector(doJuice:) withObject:self];
            if (numBonus > 0) {
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS
                        target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES]
                        forMode:NSDefaultRunLoopMode];
            }
            else {
                expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
                [task performSelector:@selector(doJuice:) withObject:self];
            }
            if ([[task defaults] boolForKey:SDRSpeakRewardKey]) {               // speak Value
                [synth startSpeakingString:[NSString stringWithFormat:@"%ld", [self juiceMS]]];
            }
            if (trialCertify == 0L) {                                           // count trial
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
                else {
                    if (trial.validTrial) {
                        blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        [self dumpIndices];
                    }
                    else {
                        blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        [self dumpIndices];
                   }
                }
                //***Temporary
                if (!trial.matchTrial) {
                    if (trial.validTrial) {
                    missReward = [[task defaults] integerForKey:SDRRewardValidMissMSKey];
                    }
                    else {
                    missReward = [[task defaults] integerForKey:SDRRewardInvalidMissMSKey];
                    }
                    volumeWrongRW = log10f(1 + 0.013*missReward);
                }
                if (trial.matchTrial) {
                    if (trial.validTrial) {
                        faReward = [[task defaults] integerForKey:SDRRewardValidFAMSKey];
                    }
                    else {
                        faReward = [[task defaults] integerForKey:SDRRewardInvalidFAMSKey];
                    }
                    volumeWrongRW = log10f(1 + 0.013*faReward);
                }
            }
            //*** Temporary
            if ([[task defaults] boolForKey:SDRDoRWLossSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] setVolume:volumeWrongRW]; // volume for FA proprtional to crReward
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
        case kEOTWrong:
            trial.toBeRedone = NO;
            consecutiveCorrect = 0;
            //if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
            //    [[NSSound soundNamed:kNotCorrectSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kNotCorrectSound] play];
            //}

            
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (trial.validTrial) {
                    hitReward = [[task defaults] integerForKey: SDRRewardValidHitMSKey];
                    crReward = [[task defaults] integerForKey: SDRRewardValidCRMSKey];
                    rewardAdjustment = [[task defaults] integerForKey: SDRValidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: SDRRewardValidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: SDRRewardValidCRMSKey];
                    }
                    if (!trial.instructTrial && [[task defaults] boolForKey:SDRCountFAKay]) {
                        blockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        [self dumpIndices];
                   }
                }
                else {
                    hitReward = [[task defaults] integerForKey: SDRRewardInvalidHitMSKey];
                    crReward = [[task defaults] integerForKey: SDRRewardInvalidCRMSKey];
                    rewardAdjustment = [[task defaults] integerForKey: SDRInvalidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[task defaults] setInteger: hitRewardNew forKey: SDRRewardInvalidHitMSKey];
                        [[task defaults] setInteger: crRewardNew forKey: SDRRewardInvalidCRMSKey];
                    }
                    if (!trial.instructTrial && [[task defaults] boolForKey:SDRCountFAKay]) {
                        blockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        [self dumpIndices];
                  }
                }
            }
            if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
                 volumeFA = 0.1 + log10f(1 + 0.013*crReward);
                [[NSSound soundNamed:kNotCorrectSound] setVolume:volumeFA]; // volume for FA proprtional to crReward
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            //Temporary
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            [task performSelector:@selector(doJuice:) withObject:self];
           break;
            
       case kEOTBroke:
            //Temporary
            if ([[task defaults] boolForKey:SDRRedoIncompValidMatchKey] && trial.matchTrial && trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[task defaults] boolForKey:SDRRedoIncompInvalidMatchKey] && trial.matchTrial && !trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[task defaults] boolForKey:SDRRedoIncompValidNonmatchKey] && !trial.matchTrial && trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[task defaults] boolForKey:SDRRedoIncompInvalidNonmatchKey] && !trial.matchTrial && !trial.validTrial) {
                trial.toBeRedone = YES;
            }
            
            
            if (tooFastBool) {
                consecutiveCorrect = 0;
                //Temporary
                //if ([[task defaults] boolForKey:SDRRedoIncompMatchKey] && trial.matchTrial) {
                //    trial.toBeRedone = YES;
                //}
                if ([[task defaults] boolForKey:SDRRedoIncompValidMatchKey] && trial.matchTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompInvalidMatchKey] && trial.matchTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompValidNonmatchKey] && !trial.matchTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompInvalidNonmatchKey] && !trial.matchTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                
                expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRBreakPunishMSKey]];
            }
            if (brokeDuringStim) {
                consecutiveCorrect = 0;
                expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRBreakPunishMSKey]];
                if ([[task defaults] boolForKey:SDRRedoIncompValidMatchKey] && trial.matchTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompInvalidMatchKey] && trial.matchTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompValidNonmatchKey] && !trial.matchTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[task defaults] boolForKey:SDRRedoIncompInvalidNonmatchKey] && !trial.matchTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
            }
            // Fall through
        default:
            if ([[task defaults] boolForKey:SDRDoSoundsKey]) {
                [[NSSound soundNamed:kBrokeSound] setVolume:0.4]; //setting volume
                [[NSSound soundNamed:kBrokeSound] play];
            }
            break;
	}
    
    // Do Rewards/time-out punishments for false alarms and misses
    if (SDRResult == kFA && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRValidFAPunishMSKey]];
    }
    else if (SDRResult == kFA && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRInvalidFAPunishMSKey]];
    }
    else if (SDRResult == kMiss && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRValidMissPunishMSKey]];
    }
    else if (SDRResult == kMiss && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[task defaults] integerForKey:SDRInvalidMissPunishMSKey]];
    }
    
	[[task dataDoc] putEvent:@"trialCertify" withData:(void *)&trialCertify];
	[[task dataDoc] putEvent:@"trialEnd" withData:(void *)&eotCode];
	[[task synthDataDevice] setSpikeRateHz:[SDRUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setEyeTargetOff];
    [[task synthDataDevice] doLeverUp];
	if (resetFlag) {
		[SDRUtilities reset];
        resetFlag = NO;
	}
    if ([task mode] == kTaskStopping || [task mode] == kTaskEnding) {	 // Requested to stop or quit
        [task setMode:kTaskIdle];
	}
	[digitalOut outputEvent:kTrialEndDigitOutCode withData:eotCode];
	
}

- (NSString *)name;
{
    return @"SDREndtrial";
}

- (LLState *)nextState {

	if ([task mode] == kTaskIdle) {
        if ([synth isSpeaking]) {
            [synth stopSpeaking];
        }
		return [[task stateSystem] stateNamed:@"SDRIdle"];
    }
//    else if ([LLSystemUtil timeIsPast:expireTime] && ![synth isSpeaking]) {
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        if (![synth isSpeaking]) {
            return [[task stateSystem] stateNamed:@"SDRIntertrial"];
        }
        else {
            return nil;
        }
	}
	else {
		return nil;
	}
}

@end
