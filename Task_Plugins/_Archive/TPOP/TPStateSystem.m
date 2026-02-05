//
//  TPStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TPStateSystem.h"
#import "TPBlockedState.h"
#import "TPEndtrialState.h"
#import "TPIdleState.h"
#import "TPIntertrialState.h"
#import "TPStartStimulusState.h"
#import "TPLeverDownState.h"
#import "TPStarttrialState.h"
#import "TPStopState.h"
#import "TPUtilities.h"
#import "TPWaitLeverDownState.h"
#import "TPWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
double          leverDownTimeS;
TPStateSystem    *stateSystem;
TrialDesc        trial;
long            trialStartTimeS;

@implementation TPStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[TPBlockedState alloc] init]];
        [self addState:[[TPEndtrialState alloc] init]];
        [self addState:[[TPIdleState alloc] init]];
        [self addState:[[TPIntertrialState alloc] init]];
        [self addState:[[TPLeverDownState alloc] init]];
        [self addState:[[TPStartStimulusState alloc] init]];
        [self addState:[[TPStarttrialState alloc] init]];
        [self addState:[[TPStopState alloc] init]];
        [self addState:[[TPWaitLeverDownState alloc] init]];
        [self addState:[[TPWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"TPIdle"] andStopState:[self stateNamed:@"TPStop"]];        
        [controller setLogging:NO];

        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kTPSavedDate]
                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kTPMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kTPTotalRunTimeS];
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
    [TPUtilities resetBlockStatus];
    [TPUtilities updateBlockStatus];
    trialCounter = 0;
}

@end
