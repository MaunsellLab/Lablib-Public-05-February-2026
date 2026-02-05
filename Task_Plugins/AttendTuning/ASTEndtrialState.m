//
// ASTEndtrialState.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTEndtrialState.h"
#import "ASTUtilities.h"

#define kMinRewardMS    10
//#define kMinTrials      4
#define kMinTrials      2
#define kInterRewardS   0.75

NSString *RewardValidHitMS, *RewardValidCRMS, *RewardValidMissMS, *RewardValidFAMS, *RewardInvalidHitMS,
        *RewardInvalidCRMS, *RewardInvalidMissMS, *RewardInvalidFAMS, *RewardJitter;
long bonusTimerCount;
long numBonus;           // number of bonus rewards

@implementation ASTEndtrialState

- (void)dumpIndices;
{
    NSLog(@" ");
    NSLog(@"Endtrial: validRepsRemaining");
//    NSLog(@"%4ld %4ld %4ld", task.pBS->validRepsRemaining[0], task.pBS->validRepsRemaining[1],
//          task.pBS->validRepsRemaining[2]);
//    NSLog(@"%4ld %4ld %4ld", task.pBS->validRepsRemaining[0], task.pBS->validRepsRemaining[1][1],
//          task.pBS->validRepsRemaining[1][2]);
//    NSLog(@"          invalidRepsRemaining");
//    NSLog(@"%4ld %4ld %4ld", task.pBS->invalidRepsRemaining[0][0], task.pBS->invalidRepsRemaining[0][1],
//          task.pBS->invalidRepsRemaining[0][2]);
//    NSLog(@"%4ld %4ld %4ld", task.pBS->invalidRepsRemaining[1][0], task.pBS->invalidRepsRemaining[1][1],
//          task.pBS->invalidRepsRemaining[1][2]);
}

// Compute the reward for the current trial
- (long)juiceMS;
{
    long rewardJitterMS;
    [self setRewardKeys];
    long rewardJitterPC = [task.defaults integerForKey:RewardJitter];
    switch (eotCode) {
        case kEOTCorrect:
             if (trial.validTrial) {
                trial.rewardMS = [task.defaults integerForKey:((trial.nonTargetTrial) ?
                                                                    RewardValidCRMS : RewardValidHitMS)];
                 rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100) ;
                 trial.rewardMS += arc4random() % (rewardJitterMS + 1);
             }
             else {
                trial.rewardMS = [task.defaults integerForKey:((trial.nonTargetTrial) ?
                                                                    RewardInvalidCRMS : RewardInvalidHitMS)];
                 rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100);
                 trial.rewardMS += arc4random() % (rewardJitterMS + 1);
             }
             if (trial.correctLoc == 0) {
               trial.rewardMS += round(trial.rewardMS*[task.defaults integerForKey:ASTLeftRewardPCKey]/100);
             }
            break;
        case kEOTWrong:
            if (trial.validTrial && trial.nonTargetTrial) {
                trial.rewardMS = [task.defaults integerForKey:RewardValidFAMS];
                rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100);
                trial.rewardMS += arc4random() % (rewardJitterMS + 1);
            }
            else if (!trial.validTrial && trial.nonTargetTrial) {
                trial.rewardMS = [task.defaults integerForKey:RewardInvalidFAMS];
                rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100);
                trial.rewardMS += arc4random() % (rewardJitterMS + 1);
            }
            else
                trial.rewardMS = 0;
            break;
        case kEOTFailed:
            if (trial.validTrial && !trial.nonTargetTrial) {
                trial.rewardMS = [task.defaults integerForKey: RewardValidMissMS];
                rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100);
                trial.rewardMS += arc4random() % (rewardJitterMS + 1);
            }
            else if (!trial.validTrial && !trial.nonTargetTrial) {
                trial.rewardMS = [task.defaults integerForKey:RewardInvalidMissMS];
                rewardJitterMS = round((trial.rewardMS * rewardJitterPC) / 100);
                trial.rewardMS += arc4random() % (rewardJitterMS + 1);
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

- (void)bonusReward:(NSTimer *)timer;
{
    [task doJuice:self];
    bonusTimerCount++;
    if (bonusTimerCount >= numBonus) {
        [timer invalidate];
    }
}

- (void)stateAction
{
    long hitReward, missReward, faReward, hitRewardNew, crRewardNew, rewardAdjustment;
    float volumeMiss, volumeWrongRW;
    long juiceDelayMS = 100;
    long ASTResult = -10;
    
    static long consecutiveCorrect = 0;

    [task.stimuli stopAllStimuli];
    long trialCertify = ([task.stimuli monitor].success) ? 0L : (0x1 << kCertifyVideoBit);
    
    // Don't do anything on trials stopped by the user
    if (task.mode == kTaskIdle) {
        eotCode = kEOTQuit;
        [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
        [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
        NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
        float data[] = {trialCertify, ASTResult};
        [task.digitalOut outputEventNames:names withData:data];
        return;
    }
    
    eotCode = task.behaveMonitor.eotCode;                   // get the preliminary eotCode from the monitor
    // kEOTWrong and kEOTCorrect from the behaveMonitor means only that the eye left the fixation window
    // before or after the target appeared, respectively. We need to decide where the saccade ended up.
    
    if (eotCode == kEOTWrong) {                             // left fixation window before response allowed
        eotCode = kEOTBroke;
    }
    else if (eotCode == kEOTCorrect) {                      // left the window during response period
        BOOL targetResp = [task.behaveMonitor inWindow:targetWindow];
        BOOL nonTargetResp = [task.behaveMonitor inWindow:nonTargetWindow];
        if ((targetResp && !trial.nonTargetTrial) || (nonTargetResp && trial.nonTargetTrial)) {      // correct target
            ASTResult = (!trial.nonTargetTrial) ? kHit : kCR;
        }
        else if ((targetResp && trial.nonTargetTrial) || (nonTargetResp && !trial.nonTargetTrial)) { // wrong target
            //eotCode = kEOTWrong;
            eotCode = (trial.nonTargetTrial) ? kEOTWrong : kEOTFailed;
            ASTResult = (trial.nonTargetTrial) ? kFA : kMiss;
        }
    }
    [task.dataDoc putEvent:@"signalDetectResult" withData:&ASTResult];
//    NSLog(@"signalDetectResult %ld", ASTResult);
    long trialsToBonus = [task.defaults floatForKey:ASTTrialsToBonusKey];
    [self setRewardKeys];
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    long testIndex = trial.trialSide[trial.correctLoc].oriIndices[kTestStim];
    long crReward = 0;
    trial.toBeRedone = NO;
    switch (eotCode) {
        case kEOTFailed:
            //if ([task.defaults boolForKey:ASTPlaySoundsKey]) {
            //    [[NSSound soundNamed:kFailedSound] setVolume:0.3]; //setting volume
            //    [[NSSound soundNamed:kFailedSound] play];
            //}
            hitReward = 0;
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (!trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        hitReward = [task.defaults integerForKey:RewardValidHitMS];
                        crReward = [task.defaults integerForKey:RewardValidCRMS];
                        rewardAdjustment = [task.defaults integerForKey: ASTValidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [task.defaults setInteger:hitRewardNew forKey:RewardValidHitMS];
                            [task.defaults setInteger:crRewardNew forKey:RewardValidCRMS];
                        }
                        if (!trial.instructTrial) {
                            if (!trial.stimTrial) {
                                task.pBS->validRepsRemaining[testIndex]--;
                            }
                            else {
                                task.pBS->validStimRepsRemaining[testIndex]--;
                            }
                        }
                    }
                    else {
                        hitReward = [task.defaults integerForKey:RewardInvalidHitMS];
                        crReward = [task.defaults integerForKey:RewardInvalidCRMS];
                        rewardAdjustment = [task.defaults integerForKey:ASTInvalidRewardAdjustmentMSKey];
                        if (crReward >= rewardAdjustment) {
                            hitRewardNew = hitReward + rewardAdjustment;
                            crRewardNew = crReward - rewardAdjustment;
                            [task.defaults setInteger: hitRewardNew forKey: RewardInvalidHitMS];
                            [task.defaults setInteger: crRewardNew forKey: RewardInvalidCRMS];
                        }
                        if (!trial.instructTrial) {
                            if (!trial.stimTrial) {
                                task.pBS->invalidRepsRemaining[testIndex]--;
                            }
                            else {
                                task.pBS->invalidStimRepsRemaining[testIndex]--;
                            }
                        }
                    }
                }
            }
            volumeMiss = 0.1 + log10f(1 + 0.013 * hitReward);
            [NSSound soundNamed:kFailedSound].volume = volumeMiss; //setting volume for FA
            [task playSoundNamed:@"wrong"];
            // Delay between saccade and juice: 100 to 200 ms
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            [task doJuice:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [task.digitalOut outputEventName:@"reward" withData:[self juiceMS]];
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            break;
        case kEOTCorrect:
            volumeWrongRW = 0;
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            [task doJuice:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [task.digitalOut outputEventName:@"reward" withData:[self juiceMS]]; //JuiceOn event
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            if (++consecutiveCorrect >= trialsToBonus) {
                numBonus = 1;
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS
                        target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES]
                        forMode:NSDefaultRunLoopMode];
                expireTime = [LLSystemUtil timeFromNow:2 * [self juiceMS] + kInterRewardS * 1000];
                consecutiveCorrect = 0;
            }

            if (trialCertify == 0L) {                                           // count trial
                if (trial.instructTrial) {
                    if (trial.validTrial) {
                        task.pBS->validInstructDone++;
                    }
                    else {
                        task.pBS->invalidInstructDone++;
                    }
                }
                else if (trial.decoyTrial) {
                    if (trial.validTrial) {
                        task.pBS->validDecoyDone++;
                    }
                    else {
                        task.pBS->invalidDecoyDone++;
                    }
                }
                else {
                    if (trial.validTrial) {
                        if (!trial.stimTrial) {
                            task.pBS->validRepsRemaining[testIndex]--;
                        }
                        else {
                            task.pBS->validStimRepsRemaining[testIndex]--;
                        }
                    }
                    else {
                        if (!trial.stimTrial) {
                            task.pBS->invalidRepsRemaining[testIndex]--;
                        }
                        else {
                            task.pBS->invalidStimRepsRemaining[testIndex]--;
                        }
                   }
                }
                //***Temporary
                if (!trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        missReward = [task.defaults integerForKey:RewardValidMissMS];
                    }
                    else {
                        missReward = [task.defaults integerForKey:RewardInvalidMissMS];
                    }
                    volumeWrongRW = log10f(1 + 0.013* missReward);
                }
                if (trial.nonTargetTrial) {
                    if (trial.validTrial) {
                        faReward = [task.defaults integerForKey:RewardValidFAMS];
                    }
                    else {
                        faReward = [task.defaults integerForKey:RewardInvalidFAMS];
                    }
                    volumeWrongRW = log10f(1 + 0.013*faReward);
                }
            }
            //*** Temporary
            if ([task.defaults boolForKey:ASTDoRWLossSoundsKey]) {
                [NSSound soundNamed:kWrongSound].volume = volumeWrongRW; // volume for FA proprtional to crReward
                [task playSoundNamed:kWrongSound];
            }
            break;
        case kEOTWrong:
            consecutiveCorrect = 0;
            if ([task.defaults boolForKey:kASTPlaySoundsKey]) {
                [[NSSound soundNamed:kWrongSound] setVolume:0.3]; //setting volume
                [task playSoundNamed:kWrongSound];
            }

            
            if (trialCertify == 0L && !trial.decoyTrial) {
                if (trial.validTrial) {
                    hitReward = [task.defaults integerForKey: RewardValidHitMS];
                    crReward = [task.defaults integerForKey: RewardValidCRMS];
                    rewardAdjustment = [task.defaults integerForKey: ASTValidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [task.defaults setInteger: hitRewardNew forKey: RewardValidHitMS];
                        [task.defaults setInteger: crRewardNew forKey: RewardValidCRMS];
                    }
                    if (!trial.instructTrial && [task.defaults boolForKey:ASTCountFAKey]) {
                        if (!trial.stimTrial) {
                            task.pBS->validRepsRemaining[testIndex]--;
                        }
                        else {
                            task.pBS->validStimRepsRemaining[testIndex]--;
                        }
                    }
                }
                else {
                    hitReward = [task.defaults integerForKey: RewardInvalidHitMS];
                    crReward = [task.defaults integerForKey: RewardInvalidCRMS];
                    
                    rewardAdjustment = [task.defaults integerForKey: ASTInvalidRewardAdjustmentMSKey];
                    if (hitReward >= rewardAdjustment)
                    {
                        hitRewardNew = hitReward - rewardAdjustment;
                        crRewardNew = crReward + rewardAdjustment;
                        [task.defaults setInteger: hitRewardNew forKey: RewardInvalidHitMS];
                        [task.defaults setInteger: crRewardNew forKey: RewardInvalidCRMS];
                    }
                    if (!trial.instructTrial && [task.defaults boolForKey:ASTCountFAKey]) {
                        if (!trial.stimTrial) {
                            task.pBS->invalidRepsRemaining[testIndex]--;
                        }
                        else {
                            task.pBS->invalidStimRepsRemaining[testIndex]--;
                        }
                    }
                }
            }
            // volume proprtional to crReward;
            if ([task.defaults boolForKey:kASTPlaySoundsKey]) {
                [NSSound soundNamed:kWrongSound].volume = 0.1 + log10f(1 + 0.013 * crReward);
                [task playSoundNamed:kWrongSound];
            }
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            [task doJuice:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [task.digitalOut outputEventName:@"reward" withData:[self juiceMS]]; //JuiceOn event
            expireTime = [LLSystemUtil timeFromNow:[self juiceMS]];
            break;
       case kEOTBroke:
            consecutiveCorrect = 0;
            trial.toBeRedone = ([task.defaults boolForKey:ASTRedoIncompValidMatchKey] && trial.nonTargetTrial &&
                                trial.validTrial);
            trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidMatchKey] && trial.nonTargetTrial &&
                                 !trial.validTrial);
            trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompValidNonmatchKey] && !trial.nonTargetTrial &&
                                 trial.validTrial);
            trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial &&
                                 !trial.validTrial);
            if (tooFastBool) {
                consecutiveCorrect = 0;
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompValidMatchKey] && trial.nonTargetTrial &&
                                     trial.validTrial);
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidMatchKey] && trial.nonTargetTrial &&
                                     !trial.validTrial);
                
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompValidNonmatchKey] && !trial.nonTargetTrial &&
                                     trial.validTrial);
                
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial &&
                                     !trial.validTrial);
                //expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTBreakPunishMSKey]];
            }
            if (brokeDuringStim) {
                consecutiveCorrect = 0;
                //expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTBreakPunishMSKey]];
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompValidMatchKey] && trial.nonTargetTrial &&
                                     trial.validTrial);
                
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidMatchKey] && trial.nonTargetTrial &&
                                     !trial.validTrial);
                
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompValidNonmatchKey] && !trial.nonTargetTrial &&
                                     trial.validTrial);
                
                trial.toBeRedone |= ([task.defaults boolForKey:ASTRedoIncompInvalidNonmatchKey] && !trial.nonTargetTrial &&
                                     !trial.validTrial);
            }
            // Fall through
        default:
            [NSSound soundNamed:kBrokeSound].volume = 0.3; //setting volume
            [task playSoundNamed:@"broke"];
            break;
    }
    
    // Do Rewards/time-out punishments for false alarms and misses
    if (ASTResult == kFA && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTValidFAPunishMSKey]];
    }
    else if (ASTResult == kFA && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTInvalidFAPunishMSKey]];
    }
    else if (ASTResult == kMiss && trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTValidMissPunishMSKey]];
    }
    else if (ASTResult == kMiss && !trial.validTrial) {
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTInvalidMissPunishMSKey]];
    }
    else if (ASTResult == -10) {
        expireTime = [LLSystemUtil timeFromNow:[task.defaults integerForKey:ASTBreakPunishMSKey]]; //break pushment
    }
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"trialCertify", @"trialEnd", nil];
    float data[] = {trialCertify, ASTResult};
    [task.digitalOut outputEventNames:names withData:data];
//    NSLog(@"trialEnd %ld", eotCode);
//    
    
    if (resetFlag) {
        [ASTUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
    [task.synthDataDevice setSpikeRateHz:[ASTUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

- (NSString *)name;
{
    return @"ASTEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"ASTIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"ASTIntertrial"];
    }
    else {
        return nil;
    }
}

- (void)setRewardKeys;
{
    RewardValidHitMS =    ASTRewardValidHitMSKey;
    RewardValidCRMS =     ASTRewardValidCRMSKey;
    RewardValidMissMS =   ASTRewardValidMissMSKey;
    RewardValidFAMS =     ASTRewardValidFAMSKey;
    RewardInvalidHitMS =  ASTRewardInvalidHitMSKey;
    RewardInvalidCRMS =   ASTRewardInvalidCRMSKey;
    RewardInvalidMissMS = ASTRewardInvalidMissMSKey;
    RewardInvalidFAMS =   ASTRewardInvalidFAMSKey;
    RewardJitter =        ASTRewardJitterKey;
}

@end
