//
//  MSEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSEndtrialState.h"
#import "MS.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"
#import "MSSpikeController.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75

@implementation MSEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        synth = [[NSSpeechSynthesizer alloc] initWithVoice:nil];
        synth.delegate = self;
    }
    return self;
}

- (NSNumber *)juiceMS;
{
    return @(trial.rewardMS);
}

//- (long)juiceMS;
//{
//    return trial.rewardMS;
//}

- (void)bonusReward:(NSTimer *) timer;
{
    [task performSelector:@selector(doJuice:) withObject:self];
    
    bonusTimerCount++;
    
    if (bonusTimerCount >= numBonus) {
        [timer invalidate];
    }
}
//- (void)spike:(NSData *)eventData eventTime:(NSNumber *)eventTime;
//{
//    TimestampData spikeData;
//    [eventData getBytes:&spikeData length:sizeof(TimestampData)];
//    if (spikeData.time >= 0 && spikeData.time < 1000) {
//        trialSpikesMS[spikeData.time]++;
//
//    }
//}
- (void)stateAction
{
    long trialCertify;
    long trialsToBonus;
    static long consecutiveCorrect = 0;
    int juiceDelayMS = 100;
    
    [task.stimuli stopAllStimuli];
    
    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    
    expireTime = [LLSystemUtil timeFromNow:0];                    // no delay, except for breaks (below)
    trialsToBonus = [[NSUserDefaults standardUserDefaults] floatForKey:MSTrialsToBonusKey];
    
    switch (eotCode) {
        case kEOTCorrect:
            redoError = NO;
            redoIncomplete = NO;
            // Delay between saccade and juice: 100 to 200 ms
            juiceDelayMS += rand() % (100 + 1);
            expireTime = [LLSystemUtil timeFromNow:juiceDelayMS];
            [task performSelector:@selector(doJuice:) withObject:self];
            [task.dataDoc putEvent:@"juiceOn"];
            [digitalOut outputEvent:kJuiceOnDigitOutCode withData:(kJuiceOnDigitOutCode + 1)]; //JuiceOn event
            expireTime = [LLSystemUtil timeFromNow:(trial.rewardMS)];
            // bonus reward
            consecutiveCorrect++;
            if (consecutiveCorrect >= trialsToBonus) {
                numBonus = 1;
                bonusTimerCount = 0;
                [[NSRunLoop mainRunLoop] addTimer:[NSTimer timerWithTimeInterval:kInterRewardS target:self selector:@selector(bonusReward:) userInfo:nil repeats:YES] forMode:NSDefaultRunLoopMode];
                expireTime = [LLSystemUtil timeFromNow:(trial.rewardMS + 500 * kInterRewardS)];
                consecutiveCorrect = 0;
            }
            if (trialCertify == 0L) {
                blockStatus.repsDone++;
                if (trial.visuallyGuided) {
                    blockStatus.visualRepsRemaining[trial.positionIndex]--;
                }
                else {
                    blockStatus.repsRemaining[trial.positionIndex]--;
                }
            }
            break;
        case kEOTFailed:
            consecutiveCorrect = 0;
            if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            redoError = [[NSUserDefaults standardUserDefaults] boolForKey:MSRedoErrorKey];
            redoIncomplete = NO;
            break;
        case kEOTWrong:
            consecutiveCorrect = 0;
            if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            redoError = [[NSUserDefaults standardUserDefaults] boolForKey:MSRedoErrorKey];
            redoIncomplete = NO;
           break;
        case kEOTIgnored:
            consecutiveCorrect = 0;
            if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
        case kEOTBroke:
            consecutiveCorrect = 0;
            redoIncomplete = [[NSUserDefaults standardUserDefaults] boolForKey:MSRedoIncompleteKey];
            if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
            // Fall through
        default:
            if ([[NSUserDefaults standardUserDefaults] boolForKey:MSDoSoundsKey]) {
                [[NSSound soundNamed:kNotCorrectSound] play];
            }
            break;
    }
    
    
    // output event
    [task.dataDoc putEvent:@"incompleteCode" withData:&incompleteCode];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    
    [task.synthDataDevice setSpikeRateHz:[MSUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [MSUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        NSLog(@"Endtrial: Task mode = %ld, setting to idle", task.mode);
        task.mode = kTaskIdle;
    }
    [digitalOut outputEvent:kTrialEndDigitOutCode withData:eotCode];
}

- (NSString *)name;
{
    return @"MSEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        if (synth.speaking) {
            [synth stopSpeaking];
        }
        return [task.stateSystem stateNamed:@"MSIdle"];
    }
    else if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"MSIntertrial"];
    }
    else {
        return nil;
    }
}

@end
