//
//  MTCStateSystem.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTCStateSystem.h"
#import "MTCUtilities.h"
#import "MTCAN.h"
#import <Lablib/LLSystemUtil.h>

#import "MTCEndtrialState.h"
#import "MTCFixonState.h"
#import "MTCIdleState.h"
#import "MTCIntertrialState.h"
#import "MTCFixateState.h"
#import "MTCSaccadeState.h"
#import "MTCStarttrialState.h"
#import "MTCStimulate.h"
#import "MTCStopState.h"

#define kAlpha          30.0
#define kBeta           5.0
#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface MTCStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation MTCStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[MTCEndtrialState alloc] init]];
        [self addState:[[MTCFixonState alloc] init]];
        [self addState:[[MTCIdleState alloc] init]];
        [self addState:[[MTCIntertrialState alloc] init]];
        [self addState:[[MTCStimulate alloc] init]];
        [self addState:[[MTCFixateState alloc] init]];
        [self addState:[[MTCSaccadeState alloc] init]];
        [self addState:[[MTCStarttrialState alloc] init]];
        [self addState:[[MTCStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MTCIdle"] andStopState:[self stateNamed:@"MTCStop"]];
        [controller setLogging:NO];
        float respWindowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTCRespWindowWidthDegKey];
        for (LocType index = 0; index < kNumLocations; index++) {
            [((LLEyeWindow *)task.respWindows[index]) setRadiusDeg:respWindowWidthDeg / 2.0];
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

// Methods related to data events follow:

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

- (void)shortSaccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    LLEyeWindow *targetRespWindow = task.respWindows[task.trial.targetLoc];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg, targetRespWindow.elevationDeg)];
}

// Adjust based only on stim 0

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // Make a few false alarms
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    long interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTCInterstimMSKey];
    long stimPeriodMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / task.stimController.frameRateHz + interstimMS;
    if ((rand() % (150000 / stimPeriodMS)) == 0) {
        LLEyeWindow *targetRespWindow = task.respWindows[task.trial.targetLoc];
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg, targetRespWindow.elevationDeg)];
    }
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float prob100 = 100.0 * (1.0 - exp(-exp(log(fabs(task.trial.directionChangeDeg) / kAlpha) * kBeta)));
    if ((rand() % 100) < prob100) {
        LLEyeWindow *targetRespWindow = task.respWindows[task.trial.targetLoc];
        if ((rand() % 25) > 0) {
            [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg,
                                                                    targetRespWindow.elevationDeg)];
        }
    }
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
