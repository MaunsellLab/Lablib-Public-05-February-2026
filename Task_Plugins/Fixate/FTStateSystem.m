//
// FTStateSystem.m
// Fixate Task
//
// Copyright 2003-2026. All rights reserved.
//

#import "FTStateSystem.h"
#import "FTBlockedState.h"
#import "FTEndtrialState.h"
#import "FTFixateState.h"
#import "FTFixonState.h"
#import "FTIdleState.h"
#import "FTIntertrialState.h"
#import "FTStartState.h"
#import "FTStarttrialState.h"
#import "FTStopState.h" 

long                     eotCode;            // End Of Trial code
BOOL                     fixated;
LLEyeWindow                *fixWindow;
FTStateSystem                *stateSystem;
TrialDesc                trial;

@implementation FTStateSystem

- (instancetype)init {

    if ((self = [super init]) != nil) {

        // create & initialize the state system's states
        [self addState:[[FTBlockedState alloc] init]];
        [self addState:[[FTEndtrialState alloc] init]];
        [self addState:[[FTFixateState alloc] init]];
        [self addState:[[FTFixonState alloc] init]];
        [self addState:[[FTIdleState alloc] init]];
        [self addState:[[FTIntertrialState alloc] init]];
        [self addState:[[FTStartState alloc] init]];
        [self addState:[[FTStarttrialState alloc] init]];
        [self addState:[[FTStopState alloc] init]];
        [self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];

        fixWindow = [[LLEyeWindow alloc] init];
        [fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] 
            floatForKey:kFTFixWindowWidthDegKey] / 2.0];

// Initialize the trialBlock that keeps track of trials and blocks

    }
    return self;
}

- (BOOL) running {

    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop;                                              // stop the system
{
    [controller stop];
}

// MARK: Lablib event handlers

-(void) trialStart:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
}

@end
