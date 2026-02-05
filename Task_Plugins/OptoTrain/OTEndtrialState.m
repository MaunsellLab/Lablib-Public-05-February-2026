//
// OTEndtrialState.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OTEndtrialState.h"
#import "OTUtilities.h"
#import <Lablib/LLSystemUtil.h>

#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@interface OTEndtrialState()
{
}

@property (assign) LLReward   reward;
@end

@implementation OTEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
    }
    return self;
}

- (void)stateAction
{
    long eotCode;
    
    [OTTask.stimuli stopAllStimuli];
    [OTTask.stimuli setDiodeGate:kGateLow leverGate:kGateLow];     // disable both triggers
    long trialCertify = [OTTask.stimuli monitor].success ? 0L : (0x1 << kCertifyVideoBit);
    if (OTTask.mode == kTaskIdle) {
        eotCode = kEOTQuit;
    }
    else if (OTTask.behaveMonitor.doFreeRun) {
        eotCode = kEOTCorrect;
    }
    else {
        eotCode = OTTask.behaveMonitor.eotCode;
    }
    BlockStatus bStatus = *OTTask.pBS;
    switch (eotCode) {
        case kEOTCorrect:
            // If we are set up to trigger on lever up, do that now
            expireTime = [LLSystemUtil timeFromNow:
                          [OTTask.defaults integerForKey:kOTPostResponseMSKey]];
            if (bStatus.optoTrigger == kLeverTrigger) {
                if (![[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]) {
                    [OTTask.dataController startScanOfType:kAnalogOutputType];  // start if no lever trigger
                }
                [OTTask timeAOScan:OTTask.stimuli.optoTrain.trainData->trainDurMS];
            }
            if (trialCertify == 0L) {                                           // count trial
                bStatus.repsRemainingEachStim[OTTask.pT->optoIndex][OTTask.pT->stimulusIndex]--;
            }
            break;
        case kEOTFailed:
            [OTTask playSoundNamed:@"failed"];
            expireTime = [LLSystemUtil timeFromNow:[OTTask.defaults integerForKey:kOTPostResponseMSKey] +
                          [OTTask.defaults integerForKey:kOTMissTimeoutMSKey]];
            if (trialCertify == 0L) {                                           // count trial
                bStatus.repsRemainingEachStim[OTTask.pT->optoIndex][OTTask.pT->stimulusIndex]--;
            }
            break;
       case kEOTWrong:
            [OTTask playSoundNamed:@"wrong"];
            expireTime = [LLSystemUtil timeFromNow:[OTTask.defaults integerForKey:kOTPostResponseMSKey] + [OTTask.defaults integerForKey:kOTErrorTimeoutMSKey]];
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        case kEOTQuit:
        default:
            expireTime = [LLSystemUtil timeFromNow:0];
            [OTTask playSoundNamed:@"broke"];
            break;
    }
    *OTTask.pBS = bStatus;
    [OTTask.behaveMonitor doRewardForEOT:eotCode];
    double endTimeS = [LLSystemUtil getTimeS];
    float minTrialTimeS = MIN(endTimeS - OTTask.trialStartTimeS, ([OTTask.defaults integerForKey:kOTIntertrialMS] +
                        OTTask.pT->preStimMS + kRTAllowanceMS) / 1000.0);
    float minRunTimeS = [OTTask.defaults floatForKey:kOTMinRunTimeS] + minTrialTimeS;
    float totalRunTimeS = [OTTask.defaults floatForKey:kOTTotalRunTimeS] + endTimeS - OTTask.trialStartTimeS;
    [OTTask.defaults setFloat:minRunTimeS forKey:kOTMinRunTimeS];
    [OTTask.defaults setFloat:totalRunTimeS forKey:kOTTotalRunTimeS];

    long reactTimeMS = (OTTask.behaveMonitor.doFreeRun) ? 250 : OTTask.behaveMonitor.reactTimeMS;
    [OTTask.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [OTTask.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [OTTask.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [OTTask.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [OTTask.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [OTTask.digitalOut outputEventName:@"trialCertify" withData:trialCertify];
    [OTTask.digitalOut outputEventName:@"trialEnd" withData:eotCode];
    [OTTask.synthDataDevice doLeverUp];
    if (OTTask.resetNeeded) {
        [OTUtilities reset];
    }
    if (OTTask.mode == kTaskStopping || OTTask.mode == kTaskEnding) {     // Requested to stop or quit
        OTTask.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"OTEndtrial";
}

- (LLState *)nextState;
{
    if (![LLSystemUtil timeIsPast:expireTime] || !OTTask.behaveMonitor.rewardDone || !OTTask.AODone) {
        return nil;
    }
    if (OTTask.mode == kTaskIdle) {
        return [OTTask.stateSystem stateNamed:@"OTIdle"];
    }
    else {
        return [OTTask.stateSystem stateNamed:@"OTIntertrial"];
    }
}

@end
