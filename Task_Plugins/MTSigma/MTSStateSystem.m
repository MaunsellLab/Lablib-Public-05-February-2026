//
// MTSStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTSStateSystem.h"
#import "MTSUtilities.h"
#import "MTSigma.h"
#import <Lablib/LLSystemUtil.h>

#import "MTSEndtrialState.h"
#import "MTSFixonState.h"
#import "MTSIdleState.h"
#import "MTSIntertrialState.h"
#import "MTSFixateState.h"
#import "MTSSaccadeState.h"
#import "MTSStarttrialState.h"
#import "MTSStimulate.h"
#import "MTSStopState.h"

@interface MTSStateSystem()

@end

@implementation MTSStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[MTSEndtrialState alloc] init]];
        [self addState:[[MTSFixonState alloc] init]];
        [self addState:[[MTSIdleState alloc] init]];
        [self addState:[[MTSIntertrialState alloc] init]];
        [self addState:[[MTSStimulate alloc] init]];
        [self addState:[[MTSFixateState alloc] init]];
        [self addState:[[MTSSaccadeState alloc] init]];
        [self addState:[[MTSStarttrialState alloc] init]];
        [self addState:[[MTSStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MTSIdle"] andStopState:[self stateNamed:@"MTSStop"]];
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
    long photodiodeTimeMS = *(long *)eventData.bytes;
    [task.synthDataDevice putSpikesForChannel:0 rateHz:kSpontRateHz startTimeMS:0 durationMS:photodiodeTimeMS];
    [task.synthDataDevice putSpikesForChannel:1 rateHz:kSpontRateHz startTimeMS:0 durationMS:photodiodeTimeMS];
}

// Adjust synthetic spike rate based only on RF stimuli
- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    // Make a few false alarms
    if (pSD->locType == kTaskLoc) {
        long interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTSInterstimMSKey];
        long stimPeriodMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / task.stimController.frameRateHz + interstimMS;
        if ((rand() % (100000 / stimPeriodMS)) == 0) {
            [task.synthDataDevice setEyeTargetOn:NSMakePoint(task.respWindow.azimuthDeg, task.respWindow.elevationDeg)];
        }
    }
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(task.respWindow.azimuthDeg, task.respWindow.elevationDeg)];
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:kSpontRateHz atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
