//
// OKPStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKPStateSystem.h"
#import "OKPEndtrialState.h"
#import "OKPIdleState.h"
#import "OKPIntertrialState.h"
#import "OKPStartStimulusState.h"
#import "OKPStarttrialState.h"
#import "OKPStopState.h"
#import "OKPUtilities.h"
#import "OKPWaitResponseState.h"

#define kFARate     10

long            eotCode;            // End Of Trial code
LLNoiseProfile  *profile;
OKPStateSystem   *stateSystem;
TrialDesc       trial;

@implementation OKPStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[OKPEndtrialState alloc] init]];
        [self addState:[[OKPIdleState alloc] init]];
        [self addState:[[OKPIntertrialState alloc] init]];
        [self addState:[[OKPStartStimulusState alloc] init]];
        [self addState:[[OKPStarttrialState alloc] init]];
        [self addState:[[OKPStopState alloc] init]];
        [self addState:[[OKPWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OKPIdle"] andStopState:[self stateNamed:@"OKPStop"]];
        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kOKPSavedDate]
                                                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOKPMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOKPTotalRunTimeS];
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

// MARK: Lablib event handlers

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [OKPUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
} 

@end
