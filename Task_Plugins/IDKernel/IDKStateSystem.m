//
// IDKStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDKStateSystem.h"
#import "IDKUtilities.h"
#import "IDKernel.h"
#import <Lablib/LLSystemUtil.h>

#import "IDKEndtrialState.h"
#import "IDKFixonState.h"
#import "IDKIdleState.h"
#import "IDKIntertrialState.h"
#import "IDKFixateState.h"
#import "IDKSaccadeState.h"
#import "IDKStarttrialState.h"
#import "IDKStimulate.h"
#import "IDKStopState.h"

#define kAlpha          20.0
#define kBeta           2.0
#define kMaxRateHz      48.0
#define kSpontRateHz    12.0

@interface IDKStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation IDKStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[IDKEndtrialState alloc] init]];
        [self addState:[[IDKFixonState alloc] init]];
        [self addState:[[IDKIdleState alloc] init]];
        [self addState:[[IDKIntertrialState alloc] init]];
        [self addState:[[IDKStimulate alloc] init]];
        [self addState:[[IDKFixateState alloc] init]];
        [self addState:[[IDKSaccadeState alloc] init]];
        [self addState:[[IDKStarttrialState alloc] init]];
        [self addState:[[IDKStopState alloc] init]];
        [self setStartState:[self stateNamed:@"IDKIdle"] andStopState:[self stateNamed:@"IDKStop"]];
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
    if (IDKTask.trial.changeSide == kRFDots) {
        float rateHz = [self rateForValue:IDKTask.trial.stepCohPC];
        [IDKTask.synthDataDevice setSpikeRateHz:rateHz channel:0];
    }
}

- (void)dotsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float rateHz = [self rateForValue:IDKTask.trial.baseCohPC];
    [IDKTask.synthDataDevice setSpikeRateHz:rateHz  channel:0];
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDKTask.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    [IDKTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.photodiodeTimeMS = *(long *)eventData.bytes;
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

- (void)stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDKTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    if ((rand() % 10) == 0) {                                   // occasional early response
        LLEyeWindow *theWindow = IDKTask.respWindows[rand() % 2];
        [IDKTask.synthDataDevice saccadeToEyeTarget:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
    }
}

- (void)targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    double factor = 1.0 * ((IDKTask.trial.changeIndex == kIncChange) ? 1.0 : 2.0);
    float alpha = kAlpha * factor;
    float beta = kBeta / factor;
    long stepPC = IDKTask.trial.stepCohPC + IDKTask.stimuli.noiseSign * 2 * IDKTask.trial.cohNoisePC;
    long deltaPC = (IDKTask.trial.changeIndex == kDecChange) ?
                IDKTask.trial.baseCohPC - stepPC : stepPC - IDKTask.trial.baseCohPC;
    float prob100 = 50.0 * (1.0 - exp(-deltaPC / alpha * beta));
    
    long chosenSide = ((rand() % 50) < prob100) ? IDKTask.trial.changeSide : (rand() % kNumSides);
    LLEyeWindow *theWindow = IDKTask.respWindows[chosenSide];
   [IDKTask.synthDataDevice setEyeTargetOn:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDKTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDKTask.synthDataDevice setOffsetDeg:IDKTask.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDKTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDKTask.synthDataDevice setEyeTargetOff];
    [IDKTask.synthDataDevice doLeverUp];
}

@end
