//
// TOEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TOEndtrialState.h"
#import "TOUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface TOEndtrialState()
@property (assign) LLReward   reward;
@end

@implementation TOEndtrialState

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
    [task.dataController setAOPowerToMinimumForChannel:0];
    [task.dataController setAOPowerToMinimumForChannel:1];
    [task.dataController shutter:kShutterClosed];

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    if (![task.stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    if (task.mode != kTaskIdle) {
        eotCode = task.behaveMonitor.eotCode;
    }
    long reactTimeMS = (task.behaveMonitor.doFreeRun) ? 250 : task.behaveMonitor.reactTimeMS;
    if (task.behaveMonitor.doFreeRun) {
        eotCode = kEOTCorrect;
    }
    switch (eotCode) {
        case kEOTCorrect:
            [task countTrial:trialCertify];
            break;
        case kEOTFailed:
            [task playSoundNamed:@"failed"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kTOMissTimeoutMSKey]];
            [task countTrial:trialCertify];
            break;
       case kEOTWrong:
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kTOErrorTimeoutMSKey]];
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            [task playSoundNamed:@"broke"];
            break;
    }
    [task.behaveMonitor doRewardForEOT:eotCode];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kTOIntertrialMS] + task.trial.preStimMS + kRTAllowanceMS) / 1000.0);
    minRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kTOMinRunTimeS] + minTrialTimeS;
    totalRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kTOTotalRunTimeS] +
                                    endTimeS - task.trialStartTimeS;
    [[NSUserDefaults standardUserDefaults] setFloat:minRunTimeS forKey:kTOMinRunTimeS];
    [[NSUserDefaults standardUserDefaults] setFloat:totalRunTimeS forKey:kTOTotalRunTimeS];

    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    
    [task.digitalOut outputEventName:@"trialCertify" withData:(trialCertify)];
    [task.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [TOUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"TOEndtrial";
}

- (LLState *)nextState;
{
    if (waitingForQuench || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TOIdle"];
    }
    return [task.stateSystem stateNamed:@"TOIntertrial"];
}

@end
