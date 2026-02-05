//
// IDRStateSystem.m
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDRStateSystem.h"
#import "IDRUtilities.h"
#import "IDReadout.h"
#import <Lablib/LLSystemUtil.h>

#import "IDREndtrialState.h"
#import "IDRFixonState.h"
#import "IDRIdleState.h"
#import "IDRIntertrialState.h"
#import "IDRFixateState.h"
#import "IDRSaccadeState.h"
#import "IDRStarttrialState.h"
#import "IDRStimulate.h"
#import "IDRStopState.h"

#define kAlpha          20.0
#define kBeta           2.0
#define kMaxRateHz      48.0
#define kSpontRateHz    12.0

@interface IDRStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation IDRStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[IDREndtrialState alloc] init]];
        [self addState:[[IDRFixonState alloc] init]];
        [self addState:[[IDRIdleState alloc] init]];
        [self addState:[[IDRIntertrialState alloc] init]];
        [self addState:[[IDRStimulate alloc] init]];
        [self addState:[[IDRFixateState alloc] init]];
        [self addState:[[IDRSaccadeState alloc] init]];
        [self addState:[[IDRStarttrialState alloc] init]];
        [self addState:[[IDRStopState alloc] init]];
        [self setStartState:[self stateNamed:@"IDRIdle"] andStopState:[self stateNamed:@"IDRStop"]];
    }
    return self;
}

- (BOOL)running;
{
    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS;            // start the system running
{
    return [controller startWithCheckIntervalMS:checkMS];
}

- (void)stop;
{
    [controller stop];
}

- (float)rateForValue:(float)value;
{
    float normValue = value / 100.0;
    float rateHz = kSpontRateHz + (kMaxRateHz - kSpontRateHz) * normValue;
    return rateHz;
}

// MARK: Lablib event handlers

- (void)dotCohStepFrame:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (IDRTask.trial.changeSide == kRFDots) {
        float rateHz = [self rateForValue:IDRTask.trial.stepCohPC];
        [IDRTask.synthDataDevice setSpikeRateHz:rateHz channel:0];
    }
}

- (void)dotsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float rateHz = [self rateForValue:IDRTask.trial.baseCohPC];
    [IDRTask.synthDataDevice setSpikeRateHz:rateHz  channel:0];
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDRTask.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    [IDRTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.photodiodeTimeMS = *(long *)eventData.bytes;
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

- (void)stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDRTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    if ((rand() % 50) == 0) {                                   // occasional early response
        LLEyeWindow *theWindow = IDRTask.respWindows[rand() % 2];
        [IDRTask.synthDataDevice saccadeToEyeTarget:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
    }
}

- (void)targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long noiseStepPC = IDRTask.trial.stepCohPC + IDRTask.stimuli.prefNoiseSign * IDRTask.trial.prefCohNoisePC +
                                            IDRTask.stimuli.probeNoiseSign * IDRTask.trial.probeCohNoisePC;
    // If this trial is a decrement trial, flip the sign so that
    // larger-magnitude decrements correspond to *larger positive* DV
    double DV = (IDRTask.trial.changeIndex == kIncChange) ?
                        (noiseStepPC - IDRTask.trial.baseCohPC) : -(noiseStepPC - IDRTask.trial.baseCohPC);
    double k = 0.1;  // 0.1–0.15; exact choice won't affect kernel *ratio*
    double pCorrect = 1.0 / (1.0 + exp(-k * DV));  // DV >= 0 most of the time, detection spans 50% to 100%
    double u = (double)rand() / (RAND_MAX + 1.0);
    long chosenSide = (u < pCorrect) ? IDRTask.trial.changeSide : kNumSides - 1 - IDRTask.trial.changeSide;
    LLEyeWindow *theWindow = IDRTask.respWindows[chosenSide];
    [IDRTask.synthDataDevice setEyeTargetOn:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDRTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDRTask.synthDataDevice setOffsetDeg:IDRTask.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDRTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDRTask.synthDataDevice setEyeTargetOff];
    [IDRTask.synthDataDevice doLeverUp];
}

@end
