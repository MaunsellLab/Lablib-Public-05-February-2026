//
// MTOStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTOStateSystem.h"
#import "MTOUtilities.h"
#import "MTNC.h"
#import <Lablib/LLSystemUtil.h>

#import "MTOEndtrialState.h"
#import "MTOFixonState.h"
#import "MTOIdleState.h"
#import "MTOIntertrialState.h"
#import "MTOFixateState.h"
#import "MTOSaccadeState.h"
#import "MTOStarttrialState.h"
#import "MTOStimulate.h"
#import "MTOStopState.h"

#define kAlpha          30.0
#define kBeta           5.0
#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface MTOStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation MTOStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[MTOEndtrialState alloc] init]];
        [self addState:[[MTOFixonState alloc] init]];
        [self addState:[[MTOIdleState alloc] init]];
        [self addState:[[MTOIntertrialState alloc] init]];
        [self addState:[[MTOStimulate alloc] init]];
        [self addState:[[MTOFixateState alloc] init]];
        [self addState:[[MTOSaccadeState alloc] init]];
        [self addState:[[MTOStarttrialState alloc] init]];
        [self addState:[[MTOStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MTOIdle"] andStopState:[self stateNamed:@"MTOStop"]];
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

// Adjust based only on stim 0

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // Make a few false alarms
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    if (pSD->stimLoc != kTaskGabor) {
        return;
    }
    long interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTOInterstimMSKey];
    long stimPeriodMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / task.stimController.frameRateHz + interstimMS;
    if ((rand() % (100000 / stimPeriodMS)) == 0) {
        LLEyeWindow *targetRespWindow = task.respWindows[task.trial.targetLoc];
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg, targetRespWindow.elevationDeg)];
    }
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    LLEyeWindow *targetRespWindow = task.respWindows[task.trial.targetLoc];
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(targetRespWindow.azimuthDeg, targetRespWindow.elevationDeg)];
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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
