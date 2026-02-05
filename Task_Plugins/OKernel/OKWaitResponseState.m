//
// OKWaitResponseState.m
// OKernel
// Copyright 2016-2026 All rights reserved.
//

#import "OKWaitResponseState.h"
#import "OKUtilities.h"

#define kAlpha          ((blockStatus.visualStimType == kGaborType) ? 10 : 0.25)
#define kBeta           5.0

#define kDelayWeighting 0.25
#define kFAProb         0.10
#define kMinLatencyMS   100
#define kMaxLatencyMS   350
#define kDelayIncrement 25

@implementation OKWaitResponseState

- (void)stateAction;
{
    [task.dataDoc putEvent:@"waitResponse"];
    expireTime = [LLSystemUtil timeFromNow:task.behaveMonitor.reactMS];

    // Instruct the synthetic response, using appropriate psychophysics.

    float prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(fabs(trial.visualStimValue) / kAlpha) * kBeta)));
    if (trial.meanPowerMW > 0 && [profile.pulseTimesMS bytes] != NULL) {
        long numTimes = [profile.pulseTimesMS length] / sizeof(long);
        long *timesMS = (long *)[profile.pulseTimesMS bytes];         // start times for transitions in the noise 
        float *powersMW = (float *)[profile.pulsePowersMW bytes];      // powers of the pulses in the noise stimulus
        float kernelSum = 0;
        for (long timeMS = 0; timeMS < 50; timeMS++) {               // negative portion of kernel
            kernelSum += [self powerForTime:timeMS bins:numTimes times:timesMS powers:powersMW];
        }
        for (long timeMS = 50; timeMS < 100; timeMS++) {             // negative portion of kernel
            kernelSum -= [self powerForTime:timeMS bins:numTimes times:timesMS powers:powersMW];
        }
        kernelSum /= 100;                                           // normalize to ms power
        prob100 = MAX(0, MIN(100, prob100 + kernelSum * 100));
    }
    if ((rand() % 100) < prob100) {
        float latencyMS = kMinLatencyMS + (kMaxLatencyMS - kMinLatencyMS) * (100 - prob100) / 100.0;
        task.synthDataDevice.leverLatencyMS = task.synthDataDevice.lickLatencyMS = latencyMS;
        [task.synthDataDevice doLeverUp];
        [task.synthDataDevice doLick];
    }
}

- (NSString *)name;
{
    return @"OKWaitResponse";
}

- (LLState *)nextState;
{
    if (task.mode == kTaskIdle || task.behaveMonitor.state == kBehaveStateDone) {
        return [task.stateSystem stateNamed:@"OKEndtrial"];
    }
    return nil;
}

// >> CRASHING IN THIS FUNCTION
- (float)powerForTime:(long)targetTime bins:(long)numBins times:(long *)times powers:(float *)powers;
{
    static long lastBin = -1;
    long theBin = numBins;

    // Attempt to use the saved value in lastBin, to speed up the search
    if (lastBin < 0 || lastBin > numBins || times[lastBin] < targetTime) {
        theBin = numBins;
    }
    else {
        theBin = lastBin;
    }
    while (times[theBin] > targetTime && theBin > 0) {      // search down to first bin less than targetTime
        theBin--;
    }
    if (theBin < 0) {                                       // failed to find a value less than targetTime
        return 0.0;
    }
    lastBin = theBin + 1;                                   // save to speed next search
    return powers[theBin];
}

@end
