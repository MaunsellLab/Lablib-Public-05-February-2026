//
//  OPAStartStimulusState.m
//  OptiPulse2
//  Copyright 2016. All rights reserved.
//

#import "OPAStartStimulusState.h"
#import "OPAUtilities.h"

#define kAlpha          ((blockStatus.visualStimType == kGaborType) ? 10 : 0.25)
#define kBeta           5.0

#define kDelayWeighting 0.25
#define kFAProb         0.10
#define kMinLatencyMS   100
#define kMaxLatencyMS   350
#define kDelayIncrement 25

@implementation OPAStartStimulusState

- (void)stateAction;
{
    long delayOffsetMS;
    float prob100, latencyMS;


    [task.stimuli startStimulus:&trial];
    expireTime = [LLSystemUtil timeFromNow:[[NSUserDefaults standardUserDefaults] integerForKey:kOPATooFastMSKey]];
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
//        task.synthDataDevice.leverLatencyMS = 2500;
        [task.synthDataDevice doLeverUp];
    }
}

- (NSString *)name;
{
    return @"OPAStartStimulus";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle) {                            // switched to idle
        eotCode = kEOTQuit;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];;
    }
    if (!task.leverDown || (task.keyCode != -1)) {
        eotCode = kEOTWrong;
        return [task.stateSystem stateNamed:@"OPAEndtrial"];
    }
    if ([LLSystemUtil timeIsPast:expireTime]) {
        return [task.stateSystem stateNamed:@"OPAWaitResponse"];
    }
    return nil;
}

@end
