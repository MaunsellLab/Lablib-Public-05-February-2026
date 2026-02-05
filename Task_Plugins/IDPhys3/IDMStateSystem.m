//
// IDMStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDMStateSystem.h"
#import "IDMUtilities.h"
#import "IDPhys3.h"
#import <Lablib/LLSystemUtil.h>

#import "IDMEndtrialState.h"
#import "IDMFixonState.h"
#import "IDMIdleState.h"
#import "IDMIntertrialState.h"
#import "IDMFixateState.h"
#import "IDMSaccadeState.h"
#import "IDMStarttrialState.h"
#import "IDMStimulate.h"
#import "IDMStopState.h"

#define kAlpha          20.0
#define kBeta           2.0
#define kMaxRateHz      48.0
#define kSpontRateHz    12.0

@interface IDMStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation IDMStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[IDMEndtrialState alloc] init]];
        [self addState:[[IDMFixonState alloc] init]];
        [self addState:[[IDMIdleState alloc] init]];
        [self addState:[[IDMIntertrialState alloc] init]];
        [self addState:[[IDMStimulate alloc] init]];
        [self addState:[[IDMFixateState alloc] init]];
        [self addState:[[IDMSaccadeState alloc] init]];
        [self addState:[[IDMStarttrialState alloc] init]];
        [self addState:[[IDMStopState alloc] init]];
        [self setStartState:[self stateNamed:@"IDMIdle"] andStopState:[self stateNamed:@"IDMStop"]];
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
    long driftDir = IDMTask.trial.driftDirIndex;
    float maxRateHz = (driftDir == kPrefDir) ? kMaxRateHz : 0;
    float rateHz = kSpontRateHz + (maxRateHz - kSpontRateHz) * normValue;
    return rateHz;
}

// MARK: Lablib event handlers

- (void)dotCohStepFrame:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (IDMTask.trial.changeSide == kRFDots) {
        float rateHz = [self rateForValue:IDMTask.trial.stepValue];
        [IDMTask.synthDataDevice setSpikeRateHz:rateHz channel:0];
    }
}

- (void)dotsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float rateHz = [self rateForValue:IDMTask.trial.baseValue];
    [IDMTask.synthDataDevice setSpikeRateHz:rateHz  channel:0];
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDMTask.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
    [IDMTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.photodiodeTimeMS = *(long *)eventData.bytes;
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

- (void)stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDMTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    if ((rand() % 10) == 0) {                                   // occasional early response
        LLEyeWindow *theWindow = IDMTask.respWindows[rand() % 2];
        [IDMTask.synthDataDevice saccadeToEyeTarget:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
    }
}

- (void)targetsOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    double factor = 1.0 * ((IDMTask.trial.changeIndex == kIncChange) ? 1.0 : 2.0);
    float alpha = kAlpha * factor;
    float beta = kBeta / factor;
    float prob100 = 50.0 * (1.0 - exp(-(labs(IDMTask.trial.stepValue - IDMTask.trial.baseValue) / alpha * beta)));
    long chosenSide = ((rand() % 50) < prob100) ? IDMTask.trial.changeSide : (rand() % kNumSides);
    LLEyeWindow *theWindow = IDMTask.respWindows[chosenSide];
   [IDMTask.synthDataDevice setEyeTargetOn:NSMakePoint(theWindow.azimuthDeg, theWindow.elevationDeg)];
}

- (void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDMTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDMTask.synthDataDevice setOffsetDeg:IDMTask.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [IDMTask.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    [IDMTask.synthDataDevice setEyeTargetOff];
    [IDMTask.synthDataDevice doLeverUp];
}

@end
