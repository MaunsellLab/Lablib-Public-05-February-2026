//
//  IDEndtrialState.m
//
//  Copyright (c) 2006-2021. All rights reserved.
//

#import "IDEndtrialState.h"
#import "IDUtilities.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface IDEndtrialState()

@property (assign) LLReward reward;
 
@end

@implementation IDEndtrialState

- (NSNumber *)juiceUL;
{
    return @(self.reward.size);
}

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify;
    long reactTimeMS = -1;
    float totalRunTimeS, minTrialTimeS, faRate;

    [task.stimuli stopAllStimuli];
    [task.nidaq stop:nidaqTask];
    [task.nidaq setPowerToMinimum];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    expireTime = [LLSystemUtil timeFromNow:0];
    switch (eotCode) {
        case kEOTCorrect:
            reactTimeMS = (endTimeS - stimulusOnTimeS) * 1000.0;
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachValue[trial.stimIndex]--;
            }
            break;
        case kEOTFailed:
            [task playSoundNamed:@"failed" ifDefaultsKey:kIDDoSoundsKey];
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachValue[trial.stimIndex]--;
            }
            break;
       case kEOTWrong:
            reactTimeMS = (endTimeS - leverDownTimeS) * 1000.0 - trial.preStimMS;
           [task playSoundNamed:@"wrong" ifDefaultsKey:kIDDoSoundsKey];
            expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kIDErrorTimeoutMS]];
            //give timeout penalty for False Alarm
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            [task playSoundNamed:@"broke" ifDefaultsKey:kIDDoSoundsKey];
            break;
    }
    self.reward = [task.behaveMonitor.rewardCompute computeRewardForEOT:eotCode
                reactTime:reactTimeMS trialTime:trial.preStimMS
                minTrialTime:[[NSUserDefaults standardUserDefaults] integerForKey:kIDMinPreStimMSKey]
                maxTrialTime:[[NSUserDefaults standardUserDefaults] integerForKey:kIDMaxPreStimMSKey]];
    while (self.reward.count > 0) {
        [task performSelector:@selector(doJuice:) withObject:self];         // this will play sound
        if (--_reward.count > 0) {
            sleep(1.0);
        }
    }
    [task.falseHits updateWithResponse:eotCode atTrialTimeMS:(endTimeS - leverDownTimeS) * 1000];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kIDIntertrialMS] + trial.preStimMS + kRTAllowanceMS) / 1000.0);
    totalRunTimeS = endTimeS - task.trialStartTimeS;
    [task.settingsController incrementRunTimes:[[NSUserDefaults standardUserDefaults] integerForKey:kIDSubjectNumberKey]
                                    minRunTime:(float *)&minTrialTimeS totalRunTime:&totalRunTimeS];
    faRate = task.falseHits.faRate;
    [task.dataDoc putEvent:@"falseHitRate" withData:(void *)&faRate];
    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minTrialTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialCertify" withData:(long)(trialCertify)];
    [task.digitalOut outputEventName:@"trialEnd" withData:(long)(eotCode) sleepInUS:kLLDigitalSleepUS];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [IDUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Fulfill request to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"IDEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        if ([task.matlabController matlabCaughtUp]) {
            return [task.stateSystem stateNamed:@"IDIdle"];
        }
        else {
            return nil;
        }
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"IDIntertrial"];
    }
    else {
        return nil;
    }
}
@end
