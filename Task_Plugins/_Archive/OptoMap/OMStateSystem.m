//
// OMStateSystem.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "OMStateSystem.h"
#import "OMEndtrialState.h"
#import "OMIdleState.h"
#import "OMIntertrialState.h"
#import "OMReadyState.h"
#import "OMStartStimulusState.h"
#import "OMStarttrialState.h"
#import "OMStopState.h"
#import "OMUtilities.h"
#import "OMWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
BOOL            waitingForQuench;
OMStateSystem   *stateSystem;
TrialDesc       trial;
long            trialStartTimeS;

@implementation OMStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[OMEndtrialState alloc] init]];
        [self addState:[[OMIdleState alloc] init]];
        [self addState:[[OMIntertrialState alloc] init]];
        [self addState:[[OMReadyState alloc] init]];
        [self addState:[[OMStartStimulusState alloc] init]];
        [self addState:[[OMStarttrialState alloc] init]];
        [self addState:[[OMStopState alloc] init]];
        [self addState:[[OMWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OMIdle"] andStopState:[self stateNamed:@"OMStop"]];        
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

// Methods related to data events follow:

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.stimTable updateBlockStatus];
    [task.stimTable reset];
    task.trialCounter = 0;
}

@end
