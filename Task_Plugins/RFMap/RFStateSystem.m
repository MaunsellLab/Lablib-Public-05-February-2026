//
// RFStateSystem.m
//
// Copyright 2004-2026 All rights reserved.
//

#import "RFStateSystem.h"
#import "RFMapUtilityFunctions.h"
#import "RFEndtrialState.h"
#import "RFFixonState.h"
#import "RFIdleState.h"
#import "RFIntertrialState.h"
#import "RFFixateState.h"
#import "RFStartState.h"
#import "RFStarttrialState.h"
#import "RFStopState.h"

BOOL            fixated;
LLEyeWindow     *fixWindow;
BOOL            hadLeverDown;
BOOL            leverIsDown;
RFStateSystem   *stateSystem;
long            stimulusType;

@implementation RFStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the state system's states
        [self addState:[[RFEndtrialState alloc] init]];
        [self addState:[[RFFixonState alloc] init]];
        [self addState:[[RFIdleState alloc] init]];
        [self addState:[[RFIntertrialState alloc] init]];
        [self addState:[[RFFixateState alloc] init]];
        [self addState:[[RFStartState alloc] init]];
        [self addState:[[RFStarttrialState alloc] init]];
        [self addState:[[RFStopState alloc] init]];
        [self setStartState:[self stateNamed:@"RFStart"] andStopState:[self stateNamed:@"RFStop"]];    
        
        fixWindow = [[LLEyeWindow alloc] init];
        [fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kRFFixWindowWidthDegKey] / 2.0];
    }
    return self;
}

- (BOOL) running {

    return controller.running;
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop {                                        // stop the system

    [controller stop];
}

// MARK: Lablib event handlers

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
}

// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long stimType;
    static long lastStimType = -1;
    
    [eventData getBytes:&stimType length:sizeof(long)];
    if (stimType != lastStimType) {
        lastStimType = stimType;
    }
}

-(void)trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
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
