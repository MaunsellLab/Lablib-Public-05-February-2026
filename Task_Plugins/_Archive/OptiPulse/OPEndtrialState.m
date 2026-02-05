//
//  OPEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020. All rights reserved.
//

#import "OPEndtrialState.h"
#import "OPUtilities.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@implementation OPEndtrialState

- (NSNumber *)juiceUL;
{
    return @(self.reward.size);
}

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify;
    long reactTimeMS = LONG_MAX;
    float totalRunTimeS, minTrialTimeS, faRate;

    [task.stimuli stopAllStimuli];
    [task.nidaq stop:task.nidaqTask];
    [task.nidaq setPowerToMinimum];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    expireTime = [LLSystemUtil timeFromNow:0];
    switch (eotCode) {
        case kEOTCorrect:
            if (![[NSUserDefaults standardUserDefaults] boolForKey:kOPDoFreeRunKey]) {
                reactTimeMS = (endTimeS - task.stimulusOnTimeS) * 1000.0;
            }
            else {
                reactTimeMS = 0;
            }
            if (reactTimeMS < [[NSUserDefaults standardUserDefaults] integerForKey:kOPRewardedTimeMSKey]) {
                if (trialCertify == 0L) {                                           // count trial
                    blockStatus.repsRemainingEachValue[trial.visualStimIndex][trial.delayIndex]--;
               }
                break;
            }
            else {
                eotCode = kEOTFailed;           // treat as a miss
            }
            // Fall through if reactTimeMS is longer than the rewarded time
        case kEOTFailed:
            [task playSoundNamed:@"failed" ifDefaultsKey:kOPDoSoundsKey];
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachValue[trial.visualStimIndex][trial.delayIndex]--;
            }
            break;
       case kEOTWrong:
            reactTimeMS = (endTimeS - leverDownTimeS) * 1000.0 - trial.preStimMS;
            [task playSoundNamed:@"wrong" ifDefaultsKey:kOPDoSoundsKey];
            expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPErrorTimeoutMS]];
           break;
        case kEOTBroke:         // fall through
        case kEOTQuit:
        case kEOTIgnored:
        default:
            reactTimeMS = -1;
            [task playSoundNamed:@"broke" ifDefaultsKey:kOPDoSoundsKey];
            break;
    }
    self.reward = [task.rewardCompute computeRewardForEOT:eotCode reactTime:reactTimeMS trialTime:trial.preStimMS];
//    NSLog(@"OPEndtrial: react time %ld, stim Time %ld, reward size %.1f, count %ld",
//    reactTimeMS, trial.preStimMS, self.reward.size, self.reward.count);
    while (self.reward.count > 0) {
        [task performSelector:@selector(doJuice:) withObject:self];         // this will play sound
        if (--_reward.count > 0) {
            sleep(1.0);
        }
    }
    [task.falseHits updateWithResponse:eotCode atTrialTimeMS:(endTimeS - leverDownTimeS) * 1000];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kOPIntertrialMS] + trial.preStimMS + kRTAllowanceMS) / 1000.0);
    totalRunTimeS = endTimeS - task.trialStartTimeS;
    [task.settingsController incrementRunTimes:[[NSUserDefaults standardUserDefaults] integerForKey:kOPSubjectNumberKey]
                                    minRunTime:(float *)&minTrialTimeS totalRunTime:&totalRunTimeS];
    faRate = task.falseHits.faRate;
    [task.dataDoc putEvent:@"falseHitRate" withData:(void *)&faRate];
    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minTrialTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode sleepInUS:kLLDigitalSleepUS];
    [task.synthDataDevice doLeverUp];
    if (task.resetFlag) {
        [OPUtilities reset];
        task.resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Fulfill request to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"OPEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OPIdle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPIntertrial"];;
    }
    else {
        return nil;
    }
}
@end

