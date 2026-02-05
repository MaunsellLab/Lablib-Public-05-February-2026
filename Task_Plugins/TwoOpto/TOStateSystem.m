//
// TOStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TOStateSystem.h"
#import "TOEndtrialState.h"
#import "TOIdleState.h"
#import "TOIntertrialState.h"
#import "TOReadyState.h"
#import "TOStartStimulusState.h"
#import "TOStarttrialState.h"
#import "TOStopState.h"
#import "TOUtilities.h"
#import "TOWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
BOOL            waitingForQuench;
TOStateSystem   *stateSystem;
long            trialStartTimeS;

@implementation TOStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // create & initialize the state system's states
        [self addState:[[TOEndtrialState alloc] init]];
        [self addState:[[TOIdleState alloc] init]];
        [self addState:[[TOIntertrialState alloc] init]];
        [self addState:[[TOReadyState alloc] init]];
        [self addState:[[TOStartStimulusState alloc] init]];
        [self addState:[[TOStarttrialState alloc] init]];
        [self addState:[[TOStopState alloc] init]];
        [self addState:[[TOWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"TOIdle"] andStopState:[self stateNamed:@"TOStop"]];        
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
    [task resetBlockStatus];
    [task updateBlockStatus];
    task.trialCounter = 0;
}

@end
