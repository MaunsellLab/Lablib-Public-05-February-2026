//
//  OPStartStimulusState.m
//  OptiPulse
//  Copyright 2016. All rights reserved.
//

#import "OPStartStimulusState.h"
#import "OPUtilities.h"

#define kAlpha          ((blockStatus.visualStimType == kGaborType) ? 10 : 0.25)
#define kBeta           5.0

#define kDelayWeighting 0.25
#define kFAProb         0.10
#define kMinLatencyMS   100
#define kMaxLatencyMS   350
#define kDelayIncrement 25

@implementation OPStartStimulusState

- (void)stateAction;
{
    long delayOffsetMS;
    float prob100, latencyMS;


    [task.stimuli startStimulus:&trial];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPTooFastMSKey]];
    [task.dataDoc putEvent:@"stimulusOnTime"];

    // Instruct the synthetic response, using appropriate psychophysics.

    prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(fabs(trial.visualStimValue) / kAlpha) * kBeta)));
    if ((rand() % 100) < prob100) {
        latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) * (100 - prob100) / 100.0;
        if (trial.delayIndex > 0) {
            latencyMS += kDelayIncrement * (blockStatus.numDelays - trial.delayIndex);
        }
        delayOffsetMS = (trial.delayMS < 0) ? -trial.delayMS: 0;
        task.synthDataDevice.leverLatencyMS = latencyMS + delayOffsetMS;
        [task.synthDataDevice doLeverUp];
    }
}

- (NSString *)name;
{
    return @"OPStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPEndtrial"];;
    }
    if ((!task.leverDown && ![[NSUserDefaults standardUserDefaults] boolForKey:kOPDoFreeRunKey]) ||
                                                                        (task.keyCode != -1)) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"OPEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPWaitResponse"];
    }
    return nil;
}

@end
