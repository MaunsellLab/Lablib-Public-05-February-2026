//
//  IDTooFastState.m
//  IncDec
//  Copyright 2016-2021. All rights reserved.
//

#import "IDTooFastState.h"
#import "IDUtilities.h"

#define kAlpha          20
#define kBeta           2.0
#define kFAProb         0.10
#define kMinLatencyMS   100
#define kMaxLatencyMS   350
#define kDelayIncrement 25

@implementation IDTooFastState

- (void)stateAction;
{
    long delayOffsetMS = 0;
//    float prob100, latencyMS;

    stimulusOnTimeS = [LLSystemUtil getTimeS];                  // stimulus starts (right about) now
    if (trial.delayMS < 0) {
        delayOffsetMS = -trial.delayMS;
    }
    expireTime = [LLSystemUtil timeFromNow:
                  [[NSUserDefaults standardUserDefaults] integerForKey:kIDTooFastMSKey] + delayOffsetMS];

    // Instruct the synthetic response, using appropriate psychophysics.

//    prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(fabs(trial.visualStimPC - trial.visualBasePC) / kAlpha) * kBeta)));
//    if ((rand() % 100) < prob100) {
//        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) * (100 - prob100) / 100.0;
//        task.synthDataDevice.leverLatencyMS = latencyMS + delayOffsetMS;
//        [task.synthDataDevice doLeverUp];
//    }
    task.synthDataDevice.leverLatencyMS = task.synthDataDevice.lickLatencyMS = 175;
    [task.synthDataDevice doLeverUp];
    [task.synthDataDevice doLick];
}

- (NSString *)name;
{
    return @"IDTooFast";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if (!task.leverDown && ![[NSUserDefaults standardUserDefaults] boolForKey:kIDDoFreeRunKey]) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"IDEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"IDWaitResponse"];
    }
    return nil;
}

@end
