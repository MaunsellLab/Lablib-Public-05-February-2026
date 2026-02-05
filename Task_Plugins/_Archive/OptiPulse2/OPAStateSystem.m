//
//  OPAStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "OPAStateSystem.h"
#import "OPABlockedState.h"
#import "OPAEndtrialState.h"
#import "OPAIdleState.h"
#import "OPAIntertrialState.h"
#import "OPAStartStimulusState.h"
#import "OPALeverDownState.h"
#import "OPAStarttrialState.h"
#import "OPAStopState.h"
#import "OPAUtilities.h"
#import "OPAWaitLeverDownState.h"
#import "OPAWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
double          leverDownTimeS;
OPAStateSystem   *stateSystem;
TrialDesc       trial;

@implementation OPAStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[OPABlockedState alloc] init]];
        [self addState:[[OPAEndtrialState alloc] init]];
        [self addState:[[OPAIdleState alloc] init]];
        [self addState:[[OPAIntertrialState alloc] init]];
        [self addState:[[OPALeverDownState alloc] init]];
        [self addState:[[OPAStartStimulusState alloc] init]];
        [self addState:[[OPAStarttrialState alloc] init]];
        [self addState:[[OPAStopState alloc] init]];
        [self addState:[[OPAWaitLeverDownState alloc] init]];
        [self addState:[[OPAWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OPAIdle"] andStopState:[self stateNamed:@"OPAStop"]];        
        [controller setLogging:NO];

        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kOPASavedDate]
                                                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOPAMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOPATotalRunTimeS];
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

    [OPAUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
    for (cIndex = 0; cIndex < blockStatus.numVisualStim; cIndex++) {
        for (dIndex = 0; dIndex < blockStatus.numDelays; dIndex++) {
            blockStatus.repsRemainingEachValue[cIndex][dIndex] = blockStatus.numRepsEachValue[cIndex][dIndex];
            blockStatus.repsPerBlock += blockStatus.numRepsEachValue[cIndex][dIndex];
        }
    }
    task.trialCounter = 0;
    [task.falseHits clear];
} 

@end
