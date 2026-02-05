//
// TOIntertrialState.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "TOIntertrialState.h"
#import "TOUtilities.h"
#import <Lablib/LLSystemUtil.h>

@implementation TOIntertrialState

- (void)stateAction;
{
    task.trialStartTimeS = [LLSystemUtil getTimeS];
    long intertrialMS = [[NSUserDefaults standardUserDefaults] integerForKey:kTOIntertrialMS];
    long intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kTOIntertrialJitterPCKey];
    if (intertrialJitterPC > 0) {
        long intertrialJitterMS = round((intertrialMS * intertrialJitterPC) / 100.0);
        intertrialMS += rand() % (intertrialJitterMS + 1);
    }
    expireTime = [LLSystemUtil timeFromNow:intertrialMS];
    eotCode = kEOTCorrect;                            // default eot code is correct
    if (![task selectTrial]) {
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    if (task.trial.opto0PowerMW > [task.dataController maxMWForChannel:kOpto0Channel] ||
                        task.trial.opto1PowerMW > [task.dataController maxMWForChannel:kOpto1Channel]) {
        [LLSystemUtil runAlertPanelWithMessageText:@"TwoOpto" informativeText:
         @"Requested power is greater than maxiumum available"];
        task.mode = kTaskIdle;                    // all blocks have been done
        return;
    }
    LLPulseProfile *ramp0Profile = [[LLPulseProfile alloc] init];        // all values init to zero
    ramp0Profile.preDelayMS = task.trial.opto0DelayMS;
    ramp0Profile.pulseRampMS = task.trial.opto0RampMS;
    ramp0Profile.pulsePowerMW = task.trial.opto0PowerMW;
    ramp0Profile.pulseDurationMS = task.trial.opto0DurMS;
    LLPulseProfile *ramp1Profile = [[LLPulseProfile alloc] init];      // all values init to zero
    ramp1Profile.preDelayMS = task.trial.opto1DelayMS;
    ramp1Profile.pulseRampMS = task.trial.opto1RampMS;
    ramp1Profile.pulsePowerMW = task.trial.opto1PowerMW;
    ramp1Profile.pulseDurationMS = task.trial.opto1DurMS;
    [task.dataController setupAOPulse0:ramp0Profile pulse1:ramp1Profile];
    [task.dataController startDevices];
}

- (NSString *)name;
{
    return @"TOIntertrial";
}

// If we are asked to quit, we need to go to endTrial by way of startTrial, so that the endTrial events get
// posted onto a fresh trial, and not as secondary entries in the previous trial.

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || [LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"TOStarttrial"];
    }
    return nil;
}

@end
