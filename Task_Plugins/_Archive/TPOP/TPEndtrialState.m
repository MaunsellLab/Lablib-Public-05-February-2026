//
//  TPEndtrialState.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPEndtrialState.h"
#import "TPUtilities.h"

#define kMinRewardMS    10
#define kMinTrials        4
#define kInterRewardS   0.75
#define kRTAllowanceMS  200

@implementation TPEndtrialState

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
    }
    return self;
}

- (NSNumber *)juiceUL;
{
    return @([[NSUserDefaults standardUserDefaults] floatForKey:kTPRewardULKey]);
}

- (void)stateAction
{
    double endTimeS = [LLSystemUtil getTimeS];
    long trialCertify;
    long reactTimeMS = -1;
    float totalRunTimeS, minRunTimeS, minTrialTimeS;
    static long consecutiveCorrect = 0;
    
    [stimuli stopAllStimuli];
    if (trial.primaryStimType == kOnePhoton || trial.probeStimType != kNoProbe) {
        [task.nidaq setPowerToMinimum];                   // (includes a NIDAQ stop
    }

    // The computer may have failed to create the display correctly.  We check that now
    // If the computer failed, the monkey will still get rewarded for correct trial,
    // but the trial will be done over.  Other computer checks can be added here.
    
    trialCertify = 0L;
    if (![stimuli monitor].success) {
        trialCertify |= (0x1 << kCertifyVideoBit);
    }
    switch (eotCode) {
        case kEOTCorrect:
            reactTimeMS = (endTimeS - stimulusOnTimeS) * 1000.0;
            [task performSelector:@selector(doJuice:) withObject:self];         // this will play sound
            if (++consecutiveCorrect >= [[NSUserDefaults standardUserDefaults] integerForKey:kTPConseqRewardLimit]) {
                sleep(1.0);
                [task performSelector:@selector(doJuice:) withObject:self];     // bonus reward
            }
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachStim[trial.probeTrial][trial.primaryStimIndex]--;
            }
            break;
        case kEOTFailed:
            reactTimeMS = LONG_MAX;
            [task playSoundNamed:@"failed" ifDefaultsKey:kTPDoSoundsKey];
            consecutiveCorrect = 0;
            if (trialCertify == 0L) {                                           // count trial
                blockStatus.repsRemainingEachStim[trial.probeTrial][trial.primaryStimIndex]--;
            }
            break;
       case kEOTWrong:
            reactTimeMS = (endTimeS - leverDownTimeS - trial.preStimMS / 1000.0) * 1000.0;
            [task playSoundNamed:@"wrong" ifDefaultsKey:kTPDoSoundsKey];
            consecutiveCorrect = 0;
           break;
        case kEOTBroke:         // fall through
        case kEOTIgnored:
        default:
            [task playSoundNamed:@"broke" ifDefaultsKey:kTPDoSoundsKey];
            break;
    }
    minTrialTimeS = MIN(endTimeS - task.trialStartTimeS, ([[NSUserDefaults standardUserDefaults]
                                    integerForKey:kTPIntertrialMS] + trial.preStimMS + kRTAllowanceMS) / 1000.0);
    minRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kTPMinRunTimeS] + minTrialTimeS;
    totalRunTimeS = [[NSUserDefaults standardUserDefaults] floatForKey:kTPTotalRunTimeS] +
                                    endTimeS - task.trialStartTimeS;
    [[NSUserDefaults standardUserDefaults] setFloat:minRunTimeS forKey:kTPMinRunTimeS];
    [[NSUserDefaults standardUserDefaults] setFloat:totalRunTimeS forKey:kTPTotalRunTimeS];

    [task.dataDoc putEvent:@"rewardUL" withData:(void *)&trialRewardUL];
    [task.dataDoc putEvent:@"reactTimeMS" withData:(void *)&reactTimeMS];
    [task.dataDoc putEvent:@"totalRunTimeS" withData:(void *)&totalRunTimeS];
    [task.dataDoc putEvent:@"minRunTimeS" withData:(void *)&minRunTimeS];
    [task.dataDoc putEvent:@"trialCertify" withData:(void *)&trialCertify];
    [task.dataDoc putEvent:@"trialEnd" withData:(void *)&eotCode];
    [task.synthDataDevice doLeverUp];
    if (resetFlag) {
        [TPUtilities reset];
        resetFlag = NO;
    }
    if (task.mode == kTaskStopping || task.mode == kTaskEnding) {     // Requested to stop or quit
        task.mode = kTaskIdle;
    }
}

- (NSString *)name;
{
    return @"TPEndtrial";
}

- (LLState *)nextState {

    if (task.mode == kTaskIdle) {
        return [task.stateSystem stateNamed:@"TPIdle"];
    }
    return [task.stateSystem stateNamed:@"TPIntertrial"];
}

@end
