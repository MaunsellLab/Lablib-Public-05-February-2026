//
//  SDSEndtrialState.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSEndtrialState.h"
#import "SDSUtilities.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75

NSString *RewardValidHitMS, *RewardValidCRMS, *RewardValidMissMS, *RewardValidFAMS, *RewardInvalidHitMS, *RewardInvalidCRMS, *RewardInvalidMissMS, *RewardInvalidFAMS, *RewardJitter;
long RewardJitterPC;

@implementation SDSEndtrialState

- (void)dealloc;
{
    [synth release];
    [super dealloc];
}

- (void)dumpIndices;
{
    NSLog(@" ");
    NSLog(@"Endtrial: validRepsRemaining");
    NSLog(@"%4ld %4ld %4ld", IDBlockStatus.validRepsRemaining[0][0], IDBlockStatus.validRepsRemaining[0][1],
          IDBlockStatus.validRepsRemaining[0][2]);
    NSLog(@"%4ld %4ld %4ld", IDBlockStatus.validRepsRemaining[1][0], IDBlockStatus.validRepsRemaining[1][1],
          IDBlockStatus.validRepsRemaining[1][2]);
    NSLog(@"          invalidRepsRemaining");
    NSLog(@"%4ld %4ld %4ld", IDBlockStatus.invalidRepsRemaining[0][0], IDBlockStatus.invalidRepsRemaining[0][1],
          IDBlockStatus.invalidRepsRemaining[0][2]);
    NSLog(@"%4ld %4ld %4ld", IDBlockStatus.invalidRepsRemaining[1][0], IDBlockStatus.invalidRepsRemaining[1][1],
          IDBlockStatus.invalidRepsRemaining[1][2]);
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        synth = [[NSSpeechSynthesizer alloc] initWithVoice:nil];
        synth.delegate = self;
    }
  
    return self;
}

- (long)juiceMS;
{
    if (trial.attentionType == kEffort) {
        if (trial.attendLoc == 0) {
            RewardValidHitMS =    SDSLowEffortRewardValidHitMSKey;
            RewardValidCRMS =     SDSLowEffortRewardValidCRMSKey;
            RewardValidMissMS =   SDSLowEffortRewardValidMissMSKey;
            RewardValidFAMS =     SDSLowEffortRewardValidFAMSKey;
            RewardInvalidHitMS =  SDSLowEffortRewardInvalidHitMSKey;
            RewardInvalidCRMS =   SDSLowEffortRewardInvalidCRMSKey;
            RewardInvalidMissMS = SDSLowEffortRewardInvalidMissMSKey;
            RewardInvalidFAMS =   SDSLowEffortRewardInvalidFAMSKey;
            RewardJitter =        SDSLowEffortRewardJitterKey;
        }
        else if (trial.attendLoc == 1) {
            RewardValidHitMS =    SDSHighEffortRewardValidHitMSKey;
            RewardValidCRMS =     SDSHighEffortRewardValidCRMSKey;
            RewardValidMissMS =   SDSHighEffortRewardValidMissMSKey;
            RewardValidFAMS =     SDSHighEffortRewardValidFAMSKey;
            RewardInvalidHitMS =  SDSHighEffortRewardInvalidHitMSKey;
            RewardInvalidCRMS =   SDSHighEffortRewardInvalidCRMSKey;
            RewardInvalidMissMS = SDSHighEffortRewardInvalidMissMSKey;
            RewardInvalidFAMS =   SDSHighEffortRewardInvalidFAMSKey;
            RewardJitter =        SDSHighEffortRewardJitterKey;
        }
    }
    else if (trial.attentionType == kSelect) {
        RewardValidHitMS =    SDSRewardValidHitMSKey;
        RewardValidCRMS =     SDSRewardValidCRMSKey;
        RewardValidMissMS =   SDSRewardValidMissMSKey;
        RewardValidFAMS =     SDSRewardValidFAMSKey;
        RewardInvalidHitMS =  SDSRewardInvalidHitMSKey;
        RewardInvalidCRMS =   SDSRewardInvalidCRMSKey;
        RewardInvalidMissMS = SDSRewardInvalidMissMSKey;
        RewardInvalidFAMS =   SDSRewardInvalidFAMSKey;
        RewardJitter =        SDSRewardJitterKey;
    }
    
        switch (eotCode) {
            case kEOTCorrect:
                 if (trial.validTrial) {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:((trial.nonTargetTrial) ?
                                                                                           RewardValidCRMS : RewardValidHitMS)];
                     RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                     trial.rewardMS += arc4random() % (RewardJitterPC + 1);
                 }
                 else {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:((trial.nonTargetTrial) ?
                                                                                           RewardInvalidCRMS : RewardInvalidHitMS)];
                     RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                     trial.rewardMS += arc4random() % (RewardJitterPC + 1);
                 }
                
                
                if (trial.correctLoc == 0) {
                   trial.rewardMS += round(trial.rewardMS*[[NSUserDefaults standardUserDefaults] integerForKey:SDSLeftRewardPCKey]/100);
                 }
                break;
                
            case kEOTWrong:
                if (trial.validTrial && trial.nonTargetTrial) {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:RewardValidFAMS];
                    RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                    trial.rewardMS += arc4random() % (RewardJitterPC + 1);
                }
                else if (!trial.validTrial && trial.nonTargetTrial) {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidFAMS];
                    RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                    trial.rewardMS += arc4random() % (RewardJitterPC + 1);
                }
                else
                    trial.rewardMS = 0;
                break;
                
            case kEOTFailed:
                if (trial.validTrial && !trial.nonTargetTrial) {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey: RewardValidMissMS];
                    RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                    trial.rewardMS += arc4random() % (RewardJitterPC + 1);
                }
                else if (!trial.validTrial && !trial.nonTargetTrial) {
                    trial.rewardMS = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidMissMS];
                    RewardJitterPC = round((trial.rewardMS * [[NSUserDefaults standardUserDefaults] integerForKey:RewardJitter]) / 100) ;
                    trial.rewardMS += arc4random() % (RewardJitterPC + 1);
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
    long trialCertify, SDSResult, sampleIndex, testIndex;
    long trialsToBonus, hitReward, missReward, crReward, faReward, hitRewardNew, crRewardNew, rewardAdjustment;
    static long consecutiveCorrect = 0;
    float volumeMiss, volumeWrongRW;
    float volumeFA;
    int juiceDelayMS = 100;
    
    [task.stimuli stopAllStimuli];
    
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }

    // Attention type: selective or effort:
    // attendLoc=0 (Left) is Low effort and attendLoc=1 (Right) is High effort
    // trial.attentionType = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSAttentionTypeKey];
    if (trial.attentionType == kEffort) {
        if (trial.attendLoc == 0) {
            RewardValidHitMS =    SDSLowEffortRewardValidHitMSKey;
            RewardValidCRMS =     SDSLowEffortRewardValidCRMSKey;
            RewardValidMissMS =   SDSLowEffortRewardValidMissMSKey;
            RewardValidFAMS =     SDSLowEffortRewardValidFAMSKey;
            RewardInvalidHitMS =  SDSLowEffortRewardInvalidHitMSKey;
            RewardInvalidCRMS =   SDSLowEffortRewardInvalidCRMSKey;
            RewardInvalidMissMS = SDSLowEffortRewardInvalidMissMSKey;
            RewardInvalidFAMS =   SDSLowEffortRewardInvalidFAMSKey;
            RewardJitter =        SDSLowEffortRewardJitterKey;
        }
        else if (trial.attendLoc == 1) {
            RewardValidHitMS =    SDSHighEffortRewardValidHitMSKey;
            RewardValidCRMS =     SDSHighEffortRewardValidCRMSKey;
            RewardValidMissMS =   SDSHighEffortRewardValidMissMSKey;
            RewardValidFAMS =     SDSHighEffortRewardValidFAMSKey;
            RewardInvalidHitMS =  SDSHighEffortRewardInvalidHitMSKey;
            RewardInvalidCRMS =   SDSHighEffortRewardInvalidCRMSKey;
            RewardInvalidMissMS = SDSHighEffortRewardInvalidMissMSKey;
            RewardInvalidFAMS =   SDSHighEffortRewardInvalidFAMSKey;
            RewardJitter =        SDSHighEffortRewardJitterKey;
        }
    }
    else if (trial.attentionType == kSelect) {
        RewardValidHitMS =    SDSRewardValidHitMSKey;
        RewardValidCRMS =     SDSRewardValidCRMSKey;
        RewardValidMissMS =   SDSRewardValidMissMSKey;
        RewardValidFAMS =     SDSRewardValidFAMSKey;
        RewardInvalidHitMS =  SDSRewardInvalidHitMSKey;
        RewardInvalidCRMS =   SDSRewardInvalidCRMSKey;
        RewardInvalidMissMS = SDSRewardInvalidMissMSKey;
        RewardInvalidFAMS =   SDSRewardInvalidFAMSKey;
        RewardJitter =        SDSRewardJitterKey;
    }
    
    // Post the signal detection result
    //NSLog(@"trialCertify %ld", trialCertify);
    SDSResult = -1;
    if (trialCertify == 0L && !trial.instructTrial && !trial.decoyTrial) {
        switch (eotCode) {
            case kEOTCorrect:                                           // hit or correct rejection
                SDSResult = (!trial.nonTargetTrial) ? kHit : kCR;
                break;
            case kEOTFailed:                                            // miss
                SDSResult = kMiss;
                break;
            case kEOTWrong:                                             // responded early (on a match trial)
                SDSResult = kFA;
                break;
            default:                                                    // do nothing for breaks and ignores
                break;
        }
    }
    [task.dataDoc putEvent:@"signalDetectResult" withData:&SDSResult];
    NSLog(@"signalDetectResult %ld", SDSResult);
    
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    sampleIndex = trial.trialSide[trial.correctLoc].oriIndices[kSampleStim];
    testIndex = trial.trialSide[trial.correctLoc].oriIndices[kTestStim];
    trialsToBonus = [[NSUserDefaults standardUserDefaults] floatForKey:SDSTrialsToBonusKey];
    crReward = 0;
    switch (eotCode) {
        case kEOTFailed:
            //if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
            //    [[NSSound soundNamed:kFailedSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kFailedSound] play];
            //}
            consecutiveCorrect = hitReward = 0;
            trial.toBeRedone = NO;
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (!trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        hitReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardValidHitMS];
                        crReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardValidCRMS];
                        rewardAdjustment = [[NSUserDefaults standardUserDefaults] integerForKey: SDSValidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[NSUserDefaults standardUserDefaults] setInteger:hitRewardNew forKey:RewardValidHitMS];
                            [[NSUserDefaults standardUserDefaults] setInteger:crRewardNew forKey:RewardValidCRMS];
                        }
                        if (!trial.instructTrial) {
                            if (!trial.stimTrial) {
                                IDBlockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                            }
                            else {
                                IDBlockStatus.validStimRepsRemaining[sampleIndex][testIndex]--;
                            }
                        }
                    }
                    else {
                        hitReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidHitMS];
                        crReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidCRMS];
                        rewardAdjustment = [[NSUserDefaults standardUserDefaults] integerForKey:SDSInvalidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [[NSUserDefaults standardUserDefaults] setInteger: hitRewardNew forKey: RewardInvalidHitMS];
                            [[NSUserDefaults standardUserDefaults] setInteger: crRewardNew forKey: RewardInvalidCRMS];
                        }
                        if (!trial.instructTrial) {
                            if (!trial.stimTrial) {
                                IDBlockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                            }
                            else {
                                IDBlockStatus.invalidStimRepsRemaining[sampleIndex][testIndex]--;
                            }
                        }
                   }
                }
            }
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
                volumeMiss = 0.1 + log10f(1 + 0.013 * hitReward);
                [NSSound soundNamed:kFailedSound].volume = volumeMiss; //setting volume for FA
                [[NSSound soundNamed:kFailedSound] play];
            }
            // Delay between saccade and juice: 100 to 200 ms
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            NSLog(@"juice Delay %d", juiceDelayMS);
            
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            [task performSelector:@selector(doJuice:) withObject:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [stimTrainDevice outputDigitalEvent:kJuiceOnDigitOutCode withData:(kJuiceOnDigitOutCode + 1)]; //JuiceOn event
            break;
        case kEOTCorrect:
            trial.toBeRedone = NO;
            volumeWrongRW = 0;
            
            // Delay between saccade and juice: 100 to 200 ms
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];

            [task performSelector:@selector(doJuice:) withObject:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [ outputDigitalEvent:kJuiceOnDigitOutCode withData:(kJuiceOnDigitOutCode+1)]; //JuiceOn event
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            
            // bonus reward
            consecutiveCorrect++;
            expireTime = [LLSystemUtil timeFromNow:([self juiceMS])];
            if (consecutiveCorrect >= trialsToBonus) {
                numBonus = 1;
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS
                        target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES]
                        forMode:NSDefaultRunLoopMode];
                expireTime = [LLSystemUtil timeFromNow:[self juiceMS] + 500*kInterRewardS];
                consecutiveCorrect = 0;
            }

            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSSpeakRewardKey]) {               // speak Value
                [synth startSpeakingString:[NSString stringWithFormat:@"%ld", [self juiceMS]]];
            }
            if (trialCertify == 0L) {                                           // count trial
                if (trial.instructTrial) {
                    if (trial.validTrial) {
                        IDBlockStatus.validInstructDone++;
                    }
                    else {
                        IDBlockStatus.invalidInstructDone++;
                    }
                }
                else if (trial.decoyTrial) {
                    if (trial.validTrial) {
                        IDBlockStatus.validDecoyDone++;
                    }
                    else {
                        IDBlockStatus.invalidDecoyDone++;
                    }
                }
                else {
                    if (trial.validTrial) {
                        if (!trial.stimTrial) {
                            IDBlockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        }
                        else {
                            IDBlockStatus.validStimRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                    else {
                        if (!trial.stimTrial) {
                            IDBlockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        }
                        else {
                            IDBlockStatus.invalidStimRepsRemaining[sampleIndex][testIndex]--;
                        }
                   }
                }
                //***Temporary
                if (!trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        missReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardValidMissMS];
                    }
                    else {
                        missReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidMissMS];
                    }
                    volumeWrongRW = log10f(1 + 0.013*missReward);
                }
                if (trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        faReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardValidFAMS];
                    }
                    else {
                        faReward = [[NSUserDefaults standardUserDefaults] integerForKey:RewardInvalidFAMS];
                    }
                    volumeWrongRW = log10f(1 + 0.013*faReward);
                }
            }
            //*** Temporary
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoRWLossSoundsKey]) {
                [NSSound soundNamed:kNotCorrectSound].volume = volumeWrongRW; // volume for FA proprtional to crReward
                [[NSSound soundNamed:kNotCorrectSound] play];
                
            }
            break;
        case kEOTWrong:
            trial.toBeRedone = NO;
            consecutiveCorrect = 0;
            //if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
            //    [[NSSound soundNamed:kNotCorrectSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kNotCorrectSound] play];
            //}

            
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (trial.validTrial) {
                    hitReward = [[NSUserDefaults standardUserDefaults] integerForKey: RewardValidHitMS];
                    crReward = [[NSUserDefaults standardUserDefaults] integerForKey: RewardValidCRMS];
                    rewardAdjustment = [[NSUserDefaults standardUserDefaults] integerForKey: SDSValidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[NSUserDefaults standardUserDefaults] setInteger: hitRewardNew forKey: RewardValidHitMS];
                        [[NSUserDefaults standardUserDefaults] setInteger: crRewardNew forKey: RewardValidCRMS];
                    }
                    if (!trial.instructTrial && [[NSUserDefaults standardUserDefaults] boolForKey:SDSCountFAKey]) {
                        if (!trial.stimTrial) {
                            IDBlockStatus.validRepsRemaining[sampleIndex][testIndex]--;
                        }
                        else {
                            IDBlockStatus.validStimRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                }
                else {
                    hitReward = [[NSUserDefaults standardUserDefaults] integerForKey: RewardInvalidHitMS];
                    crReward = [[NSUserDefaults standardUserDefaults] integerForKey: RewardInvalidCRMS];
                    
                    rewardAdjustment = [[NSUserDefaults standardUserDefaults] integerForKey: SDSInvalidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [[NSUserDefaults standardUserDefaults] setInteger: hitRewardNew forKey: RewardInvalidHitMS];
                        [[NSUserDefaults standardUserDefaults] setInteger: crRewardNew forKey: RewardInvalidCRMS];
                    }
                    if (!trial.instructTrial && [[NSUserDefaults standardUserDefaults] boolForKey:SDSCountFAKey]) {
                        if (!trial.stimTrial) {
                            IDBlockStatus.invalidRepsRemaining[sampleIndex][testIndex]--;
                        }
                        else {
                            IDBlockStatus.invalidStimRepsRemaining[sampleIndex][testIndex]--;
                        }
                    }
                }
            }
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
                 volumeFA = 0.1 + log10f(1 + 0.013 * crReward);
                [NSSound soundNamed:kNotCorrectSound].volume = volumeFA; // volume for FA proprtional to crReward
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            // Delay between saccade and juice: 100 to 200 ms
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            NSLog(@"juice Delay %d", juiceDelayMS);
            
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            [task performSelector:@selector(doJuice:) withObject:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [stimTrainDevice outputDigitalEvent:kJuiceOnDigitOutCode withData:(kJuiceOnDigitOutCode+1)]; //JuiceOn event
           break;
            
       case kEOTBroke:
            //Temporary
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidMatchKey] && trial.nonTargetTrial && trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidMatchKey] && trial.nonTargetTrial && !trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidNonmatchKey] && !trial.nonTargetTrial && trial.validTrial) {
                trial.toBeRedone = YES;
            }
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial && !trial.validTrial) {
                trial.toBeRedone = YES;
            }
            
            
            if (tooFastBool) {
                consecutiveCorrect = 0;
                //Temporary
                //  if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompMatchKey] &&  trial.nonTargetTrial) {
                //  trial.toBeRedone = YES;
                //}
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidMatchKey] && trial.nonTargetTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidMatchKey] && trial.nonTargetTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidNonmatchKey] && !trial.nonTargetTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                
                //expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSBreakPunishMSKey]];
            }
            if (brokeDuringStim) {
                consecutiveCorrect = 0;
                //expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSBreakPunishMSKey]];
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidMatchKey] && trial.nonTargetTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidMatchKey] && trial.nonTargetTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompValidNonmatchKey] && !trial.nonTargetTrial && trial.validTrial) {
                    trial.toBeRedone = YES;
                }
                if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial && !trial.validTrial) {
                    trial.toBeRedone = YES;
                }
            }
            // Fall through
        default:
            if ([[NSUserDefaults standardUserDefaults] boolForKey:SDSDoSoundsKey]) {
                [NSSound soundNamed:kBrokeSound].volume = 0.3; //setting volume
                [[NSSound soundNamed:kBrokeSound] play];
            }
            break;
    }
    
    // Do Rewards/time-out punishments for false alarms and misses
    if (SDSResult == kFA && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSValidFAPunishMSKey]];
    }
    else if (SDSResult == kFA && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSInvalidFAPunishMSKey]];
    }
    else if (SDSResult == kMiss && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSValidMissPunishMSKey]];
    }
    else if (SDSResult == kMiss && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSInvalidMissPunishMSKey]];
    }
    else if (SDSResult == -1) {
        expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:SDSBreakPunishMSKey]]; //break pushment
    }
    
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSLog(@"trialEnd %ld", eotCode);
    [task.synthDataDevice setSpikeRateHz:[SDSUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [SDSUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
    [stimTrainDevice outputDigitalEvent:kTrialEndDigitOutCode withData:eotCode];
}

- (NSString *)name;
{
    return @"SDSEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        if (synth.speaking) {
            [synth stopSpeaking];
        }
        return [task.stateSystem stateNamed:@"SDSIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        if (!synth.speaking) {
            return [task.stateSystem stateNamed:@"SDSIntertrial"];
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
