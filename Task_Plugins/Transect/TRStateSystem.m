//
// TRStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "TRStateSystem.h"
#import "TREndtrialState.h"
#import "TRIdleState.h"
#import "TRIntertrialState.h"
#import "TRReadyState.h"
#import "TRStartStimulusState.h"
#import "TRStarttrialState.h"
#import "TRStopState.h"
#import "TRUtilities.h"
#import "TRWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
BOOL            waitingForQuench;
TRStateSystem   *stateSystem;
TrialDesc       trial;
long            trialStartTimeS;

@implementation TRStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[TREndtrialState alloc] init]];
        [self addState:[[TRIdleState alloc] init]];
        [self addState:[[TRIntertrialState alloc] init]];
        [self addState:[[TRReadyState alloc] init]];
        [self addState:[[TRStartStimulusState alloc] init]];
        [self addState:[[TRStarttrialState alloc] init]];
        [self addState:[[TRStopState alloc] init]];
        [self addState:[[TRWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"TRIdle"] andStopState:[self stateNamed:@"TRStop"]];        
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
    trBlockStatus.blocksDone = 0;
    [task.stimuli clearDoneTable];
    [task.stimuli updateBlockStatus];
    task.trialCounter = 0;
}

@end
