//
// OKPEndtrialState.m
//
// Copyright 2006-2026. All rights reserved.
//

#import "OKPEndtrialState.h"
#import "OKPUtilities.h"

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@implementation OKPEndtrialState

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify, rewardedTimeMS;
    long reactTimeMS = LONG_MAX;
    float totalRunTimeS, minTrialTimeS;
    
    [task.stimuli stopAllStimuli];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    expireTime = [LLSystemUtil timeFromNow:0];
    if (task.mode != kTaskIdle) {
        eotCode = task.behaveMonitor.eotCode;
        reactTimeMS = task.behaveMonitor.reactTimeMS;
        switch (eotCode) {
            case kEOTCorrect:
                rewardedTimeMS = task.behaveMonitor.reactMS;
                    if (reactTimeMS <= rewardedTimeMS) {
                    if (trialCertify == 0L) {                                           // count this trial
                        blockStatus.repsRemainingEachValue[trial.visualStimIndex][trial.optoIndex]--;
                    }
                    break;
                }
                else {
                    eotCode = kEOTFailed;           // treat as a miss
                }
                // Fall through if reactTimeMS is longer than the rewarded time
            case kEOTFailed:
                [task playSoundNamed:@"failed"];
                if (trialCertify == 0L) {                                           // count this trial
                    blockStatus.repsRemainingEachValue[trial.visualStimIndex][trial.optoIndex]--;
                }
                expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kOKPMissTimeoutMSKey]];
                break;
           case kEOTWrong:
                [task playSoundNamed:@"wrong"];
                expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kOKPErrorTimeoutMSKey]];
               break;
            case kEOTBroke:         // fall through
            case kEOTQuit:
            case kEOTIgnored:
            default:
                reactTimeMS = -1;
                [task playSoundNamed:@"broke"];
                break;
        }
        [task.behaveMonitor doRewardForEOT:eotCode];
    }
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, (task.behaveMonitor.intertrialMS + trial.preStimMS +
                                                          kRTAllowanceMS) / 1000.0);
    totalRunTimeS = endTimeS - task.trialStartTimeS;
    [task.settingsController incrementRunTimes:task.behaveMonitor.subjectNumber
                                    minRunTime:(float *)&minTrialTimeS totalRunTime:&totalRunTimeS];
    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minTrialTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"extendedEOT" withData:(void *)&eotCode];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.synthDataDevice doLeverUp];
    if (task.resetFlag) {
        [OKPUtilities reset];
        task.resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Fulfill request to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"OKPEndtrial";
}

- (LLState *)nextState {

    if (!task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OKPIdle"];
    }
    if ([LLSystemUtil timeIsPast:expireTime] && !task.stimuli.stimulusActive) {
        return [task.stateSystem stateNamed:@"OKPIntertrial"];
    }
    else {
        return nil;
    }
}
@end
