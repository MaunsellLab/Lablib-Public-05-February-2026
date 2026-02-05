//
// IDPStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDPStateSystem.h"
#import "IDPUtilities.h"
#import "IDPsych.h"
#import <Lablib/LLSystemUtil.h>

#import "IDPEndtrialState.h"
#import "IDPFixonState.h"
#import "IDPIdleState.h"
#import "IDPIntertrialState.h"
#import "IDPFixateState.h"
#import "IDPSaccadeState.h"
#import "IDPStarttrialState.h"
#import "IDPStimulate.h"
#import "IDPStopState.h"

#define kAlpha          25.0
#define kBeta           2.0
#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface IDPStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation IDPStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[IDPEndtrialState alloc] init]];
        [self addState:[[IDPFixonState alloc] init]];
        [self addState:[[IDPIdleState alloc] init]];
        [self addState:[[IDPIntertrialState alloc] init]];
        [self addState:[[IDPStimulate alloc] init]];
        [self addState:[[IDPFixateState alloc] init]];
        [self addState:[[IDPSaccadeState alloc] init]];
        [self addState:[[IDPStarttrialState alloc] init]];
        [self addState:[[IDPStopState alloc] init]];
        [self setStartState:[self stateNamed:@"IDPIdle"] andStopState:[self stateNamed:@"IDPStop"]];
        float respWindowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kIDPRespWindowWidthDegKey];
        for (LocType index = 0; index < kNumLocations; index++) {
            [task.respWindows[index] setRadiusDeg:respWindowWidthDeg / 2.0];
        }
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

// MARK: Lablib event handlers

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.photodiodeTimeMS = *(long *)eventData.bytes;
    [task.synthDataDevice putSpikesForChannel:0 rateHz:kSpontRateHz startTimeMS:0 durationMS:self.photodiodeTimeMS];
    [task.synthDataDevice putSpikesForChannel:1 rateHz:kSpontRateHz startTimeMS:0 durationMS:self.photodiodeTimeMS];
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    LLEyeWindow *targetRespWindow;

    float alpha = (task.trial.stepDir == (StepDir)kIncTaskMode) ? kAlpha : kAlpha * 2;
    float beta = kBeta;
    
    float prob100 = 100.0 * (1.0 - exp(-(fabsf(task.trial.stepCohPC - task.trial.baseCohPC) / alpha * beta)));
    
    if (prob100 < 80 && ((rand() % 100) < 90)) {
        targetRespWindow = task.respWindows[kDotsRight];
    }
    else {
        if ((rand() % 100) < prob100) {
            targetRespWindow = task.respWindows[task.trial.changeLoc];
        }
        else {
            targetRespWindow = task.respWindows[1 - task.trial.changeLoc];
        }
    }
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg, targetRespWindow.elevationDeg)];
}

-(void) trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:0.0 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
