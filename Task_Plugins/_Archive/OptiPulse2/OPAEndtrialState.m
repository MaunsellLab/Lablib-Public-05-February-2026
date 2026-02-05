//
//  OPAEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020. All rights reserved.
//

#import "OPAEndtrialState.h"
#import "OPAUtilities.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@implementation OPAEndtrialState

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
    expireTime = [LLSystemUtil timeFromNow: 0];

    switch (eotCode) {
        case kEOTCorrect:
            reactTimeMS = (endTimeS - task.stimulusOnTimeS) * 1000.0;
            if (reactTimeMS < [[NSUserDefaults standardUserDefaults] integerForKey:kOPARewardedTimeMSKey]) {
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
            [task playSoundNamed:@"failed" ifDefaultsKey:kOPADoSoundsKey];
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachValue[trial.visualStimIndex][trial.delayIndex]--;
            }
            break;
       case kEOTWrong:
            reactTimeMS = (endTimeS - leverDownTimeS) * 1000.0 - trial.preStimMS;
            [task playSoundNamed:@"wrong" ifDefaultsKey:kOPADoSoundsKey];
            expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPAErrorTimeoutMS]];
           break;
        case kEOTBroke:         // fall through
        case kEOTQuit:
        case kEOTIgnored:
        default:
            reactTimeMS = -1;
            [task playSoundNamed:@"broke" ifDefaultsKey:kOPADoSoundsKey];
            break;
    }
    self.reward = [task.rewardCompute computeRewardForEOT:eotCode reactTime:reactTimeMS trialTime:trial.preStimMS];
    while (self.reward.count > 0) {
        [task performSelector:@selector(doJuice:) withObject:self];         // this will play sound
        if (--_reward.count > 0) {
            sleep(1.0);
        }
    }
    [task.falseHits updateWithResponse:eotCode atTrialTimeMS:(endTimeS - leverDownTimeS) * 1000];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kOPAIntertrialMS] + trial.preStimMS + kRTAllowanceMS) / 1000.0);
    totalRunTimeS = endTimeS - task.trialStartTimeS;
    [task.settingsController incrementRunTimes:[[NSUserDefaults standardUserDefaults] integerForKey:kOPASubjectNumberKey]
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
        [OPAUtilities reset];
        task.resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Fulfill request to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"OPAEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OPAIdle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPAIntertrial"];;
    }
    else {
        return nil;
    }
}
@end
