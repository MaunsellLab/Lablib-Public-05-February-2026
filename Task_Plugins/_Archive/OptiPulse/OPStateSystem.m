//
//  OPStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPStateSystem.h"
#import "OPBlockedState.h"
#import "OPEndtrialState.h"
#import "OPIdleState.h"
#import "OPIntertrialState.h"
#import "OPStartStimulusState.h"
#import "OPLeverDownState.h"
#import "OPStarttrialState.h"
#import "OPStopState.h"
#import "OPUtilities.h"
#import "OPWaitLeverDownState.h"
#import "OPWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
double          leverDownTimeS;
OPStateSystem   *stateSystem;
TrialDesc       trial;

@implementation OPStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[OPBlockedState alloc] init]];
        [self addState:[[OPEndtrialState alloc] init]];
        [self addState:[[OPIdleState alloc] init]];
        [self addState:[[OPIntertrialState alloc] init]];
        [self addState:[[OPLeverDownState alloc] init]];
        [self addState:[[OPStartStimulusState alloc] init]];
        [self addState:[[OPStarttrialState alloc] init]];
        [self addState:[[OPStopState alloc] init]];
        [self addState:[[OPWaitLeverDownState alloc] init]];
        [self addState:[[OPWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OPIdle"] andStopState:[self stateNamed:@"OPStop"]];        
        [controller setLogging:NO];

        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kOPSavedDate]
                                                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOPMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOPTotalRunTimeS];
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

- (void) stop;                                             // stop the system
{
    [controller stop];
}

// Methods related to data events follow:

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long cIndex, dIndex;

    [OPUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
    for (cIndex = 0; cIndex < blockStatus.numVisualStim; cIndex++) {
        for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
            blockStatus.repsRemainingEachValue[cIndex][dIndex] = blockStatus.numRepsEachValue[cIndex];
        }
        blockStatus.repsPerBlock += blockStatus.numRepsEachValue[cIndex] * blockStatus.numDelays;
    }
    task.trialCounter = 0;
    [task.falseHits clear];
}

@end
