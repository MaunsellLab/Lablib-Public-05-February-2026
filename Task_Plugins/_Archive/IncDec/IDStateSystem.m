//
//  IDStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "IDStateSystem.h"
#import "IDBlockedState.h"
#import "IDEndtrialState.h"
#import "IDIdleState.h"
#import "IDIntertrialState.h"
#import "IDStartStimulusState.h"
#import "IDLeverDownState.h"
#import "IDLeverFixationState.h"
#import "IDRampDoneState.h"
#import "IDStarttrialState.h"
#import "IDStopState.h"
#import "IDTooFastState.h"
#import "IDUtilities.h"
#import "IDWaitLeverDownState.h"
#import "IDWaitResponseState.h"

#define kFARate     10

StimType        currentStimType;
long            eotCode;            // End Of Trial code
double          leverDownTimeS;
IDStateSystem   *stateSystem;
TrialDesc       trial;

@implementation IDStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states
        [self addState:[[IDBlockedState alloc] init]];
        [self addState:[[IDEndtrialState alloc] init]];
        [self addState:[[IDIdleState alloc] init]];
        [self addState:[[IDIntertrialState alloc] init]];
        [self addState:[[IDLeverDownState alloc] init]];
        [self addState:[[IDRampDoneState alloc] init]];
        [self addState:[[IDStartStimulusState alloc] init]];
        [self addState:[[IDStarttrialState alloc] init]];
        [self addState:[[IDStopState alloc] init]];
        [self addState:[[IDTooFastState alloc] init]];
        [self addState:[[IDWaitLeverDownState alloc] init]];
        [self addState:[[IDLeverFixationState alloc] init]];
        [self addState:[[IDWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"IDIdle"] andStopState:[self stateNamed:@"IDStop"]];

        [controller setLogging:NO];

        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kIDSavedDate]
                                                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kIDMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kIDTotalRunTimeS];
        }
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
    long cIndex;

    [IDUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
    for (cIndex = 0; cIndex < blockStatus.numStim; cIndex++) {
        blockStatus.repsRemainingEachValue[cIndex] = blockStatus.numRepsEachValue[cIndex];
        blockStatus.repsPerBlock += blockStatus.numRepsEachValue[cIndex];
    }
    trialCounter = 0;
}

@end
