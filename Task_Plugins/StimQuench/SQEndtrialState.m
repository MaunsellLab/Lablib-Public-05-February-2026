//
// SQEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "SQEndtrialState.h"
#import "SQUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface SQEndtrialState()
@property (assign) LLReward   reward;
@end

@implementation SQEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
    }
    return self;
}

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify;
    float totalRunTimeS, minRunTimeS, minTrialTimeS;

    [task.stimuli stopAllStimuli];
    [task.dataController stopScanOfType:kAnalogOutputType];
    [task.dataController setAOPowerToMinimum];
    [task.dataController shutter:kShutterClosed];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    if (task.mode != kTaskIdle) {
        SQEotCode = task.behaveMonitor.eotCode;
    }
    long reactTimeMS = (task.behaveMonitor.doFreeRun) ? 250 : task.behaveMonitor.reactTimeMS;
    if (task.behaveMonitor.doFreeRun) {
        SQEotCode = kEOTCorrect;
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    switch (SQEotCode) {
        case kEOTCorrect:
            expireTime = [LLSystemUtil timeFromNow:[defaults integerForKey:kSQPostResponseMSKey]];
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachStim[trial.stimulusIndex]--;
            }
            break;
        case kEOTFailed:
            [task playSoundNamed:@"failed"];
            expireTime = [LLSystemUtil timeFromNow:[defaults integerForKey:kSQPostResponseMSKey] +
                                        [defaults integerForKey:kSQMissTimeoutMSKey]];
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachStim[trial.stimulusIndex]--;
            }
            break;
       case kEOTWrong:
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:[defaults integerForKey:kSQPostResponseMSKey] +
                                        [defaults integerForKey:kSQErrorTimeoutMSKey]];
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            expireTime = [LLSystemUtil timeFromNow:0];
            [task playSoundNamed:@"broke"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:SQEotCode];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([defaults integerForKey:kSQIntertrialMS] +
                                                          trial.preStimMS + kRTAllowanceMS) / 1000.0);
    minRunTimeS = [defaults floatForKey:kSQMinRunTimeS] + minTrialTimeS;
    totalRunTimeS = [defaults floatForKey:kSQTotalRunTimeS] +
                                    endTimeS - task.trialStartTimeS;
    [defaults setFloat:minRunTimeS forKey:kSQMinRunTimeS];
    [defaults setFloat:totalRunTimeS forKey:kSQTotalRunTimeS];

    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&SQEotCode];
    [task.digitalOut outputEventName:@"trialCertify" withData:trialCertify];
    [task.digitalOut outputEventName:@"trialEnd" withData:SQEotCode];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [SQUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"SQEndtrial";
}

- (LLState *)nextState;
{
    if (![LLSystemUtil timeIsPast:expireTime] || waitingForQuench || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"SQIdle"];
    }
    return [task.stateSystem stateNamed:@"SQIntertrial"];
}

@end
