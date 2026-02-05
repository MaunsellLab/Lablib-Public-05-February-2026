//
// SQStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "SQStateSystem.h"
#import "SQEndtrialState.h"
#import "SQIdleState.h"
#import "SQIntertrialState.h"
#import "SQReadyState.h"
#import "SQStartStimulusState.h"
#import "SQStarttrialState.h"
#import "SQStopState.h"
#import "SQUtilities.h"
#import "SQWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            SQEotCode;            // End Of Trial code
BOOL            waitingForQuench;
SQStateSystem   *stateSystem;
TrialDesc       trial;
long            trialStartTimeS;

@implementation SQStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[SQEndtrialState alloc] init]];
        [self addState:[[SQIdleState alloc] init]];
        [self addState:[[SQIntertrialState alloc] init]];
        [self addState:[[SQReadyState alloc] init]];
        [self addState:[[SQStartStimulusState alloc] init]];
        [self addState:[[SQStarttrialState alloc] init]];
        [self addState:[[SQStopState alloc] init]];
        [self addState:[[SQWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"SQIdle"] andStopState:[self stateNamed:@"SQStop"]];        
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

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [SQUtilities resetBlockStatus];
    [SQUtilities updateBlockStatus];
    task.trialCounter = 0;
}

@end
