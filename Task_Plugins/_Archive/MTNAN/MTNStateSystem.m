//
//  MTNStateSystem.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "MTNStateSystem.h"
#import "MTNUtilities.h"
#import "MTNAN.h"
#import <Lablib/LLSystemUtil.h>

#import "MTNEndtrialState.h"
#import "MTNFixonState.h"
#import "MTNIdleState.h"
#import "MTNIntertrialState.h"
#import "MTNFixateState.h"
#import "MTNSaccadeState.h"
#import "MTNStarttrialState.h"
#import "MTNStimulate.h"
#import "MTNStopState.h"

#define kAlpha          30.0
#define kBeta           5.0
#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface MTNStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];

@implementation MTNStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[MTNEndtrialState alloc] init]];
        [self addState:[[MTNFixonState alloc] init]];
        [self addState:[[MTNIdleState alloc] init]];
        [self addState:[[MTNIntertrialState alloc] init]];
        [self addState:[[MTNStimulate alloc] init]];
        [self addState:[[MTNFixateState alloc] init]];
        [self addState:[[MTNSaccadeState alloc] init]];
        [self addState:[[MTNStarttrialState alloc] init]];
        [self addState:[[MTNStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MTNIdle"] andStopState:[self stateNamed:@"MTNStop"]];
        [controller setLogging:NO];
        float respWindowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kMTNRespWindowWidthDegKey];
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

// Adjust based only on stim 0

- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // Make a few false alarms
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    if (pSD->stimLoc != kTaskGabor) {
        return;
    }
    long interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTNInterstimMSKey];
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
