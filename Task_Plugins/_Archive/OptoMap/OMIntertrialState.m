//
// OMIntertrialState.m
//
// Copyright 2017-2025 All rights reserved.
//

#import "OMIntertrialState.h"
#import "OMUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation OMIntertrialState

- (void)stateAction;
{
    long intertrialMS, intertrialJitterPC, intertrialJitterMS;

    task.trialStartTimeS = [LLSystemUtil getTimeS];
    intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kOMIntertrialMS];
    intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kOMIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;                            // default eot code is correct
    if (![task.stimTable selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (trial.optoPowerMW > [task.dataController maxMWForChannel:kOptoChannel] ||
                        trial.quenchPowerMW > [task.dataController maxMWForChannel:kQuenchChannel]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"OptoMap" informativeText:
         @"Requested power is greater than maxiumum available"];
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    LLPulseProfile *rampProfile = [[LLPulseProfile alloc] init];        // all values init to zero
    rampProfile.preDelayMS = MAX(0, trial.optoDelayMS);
    rampProfile.pulseRampMS = trial.optoRampMS;
    rampProfile.pulsePowerMW = trial.optoPowerMW;
    rampProfile.pulseDurationMS = trial.optoDurMS;
    LLPulseProfile *quenchProfile = [[LLPulseProfile alloc] init];      // all values init to zero
    quenchProfile.preDelayMS = trial.quenchDelayMS - ((trial.optoDelayMS >= 0) ? 0 : -trial.optoDelayMS);
    quenchProfile.pulseDurationMS = trial.quenchDurMS;
    quenchProfile.pulsePowerMW = trial.quenchPowerMW;
    [task.dataController setupAOPulse0:rampProfile pulse1:quenchProfile];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"OMIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OMStarttrial"];
    }
    return nil;
}

@end
