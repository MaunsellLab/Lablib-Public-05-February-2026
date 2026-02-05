//
// OMEndtrialState.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "OMEndtrialState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface OMEndtrialState()
@property (assign) LLReward   reward;
@end

@implementation OMEndtrialState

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
        eotCode = task.behaveMonitor.eotCode;
    }
    long reactTimeMS = (task.behaveMonitor.doFreeRun) ? 250 : task.behaveMonitor.reactTimeMS;
    if (task.behaveMonitor.doFreeRun) {
        eotCode = kEOTCorrect;
    }
    switch (eotCode) {
        case kEOTCorrect:
            if (trialCertify == 0L) {                                           // count trial
                [task.stimTable tallyStim];
            }
            break;
        case kEOTFailed:
            [task playSoundNamed:@"failed"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kOMMissTimeoutMSKey]];
            if (trialCertify == 0L) {                                           // count trial
                [task.stimTable tallyStim];
            }
            break;
       case kEOTWrong:
            [task playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:
                                        [[NSUserDefaults standardUserDefaults] integerForKey:kOMErrorTimeoutMSKey]];
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            [task playSoundNamed:@"broke"];
            break;
    }
    float rewardSize = [task.behaveMonitor doRewardForEOT:eotCode];
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kOMIntertrialMS] + trial.preStimMS + kRTAllowanceMS) / 1000.0);
    minRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kOMMinRunTimeS] + minTrialTimeS;
    totalRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kOMTotalRunTimeS] +
                                    endTimeS - task.trialStartTimeS;
    [[NSUserDefaults standardUserDefaults] setFloat:minRunTimeS forKey:kOMMinRunTimeS];
    [[NSUserDefaults standardUserDefaults] setFloat:totalRunTimeS forKey:kOMTotalRunTimeS];

    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    NSArray *names = [NSArray arrayWithObjects:@"reward", @"trialCertify", @"trialEnd", nil];
    float data[] = {rewardSize, trialCertify, eotCode};
    [task.digitalOut outputEventNames:names withData:data];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [OMUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"OMEndtrial";
}

- (LLState *)nextState;
{
    if (waitingForQuench || !task.behaveMonitor.rewardDone) {
        return nil;
    }
    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"OMIdle"];
    }
    return [task.stateSystem stateNamed:@"OMIntertrial"];
}

@end
