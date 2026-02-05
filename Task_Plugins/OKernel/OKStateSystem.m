//
// OKStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OKStateSystem.h"
#import "OKEndtrialState.h"
#import "OKIdleState.h"
#import "OKIntertrialState.h"
#import "OKStartStimulusState.h"
#import "OKStarttrialState.h"
#import "OKStopState.h"
#import "OKUtilities.h"
#import "OKWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
LLNoiseProfile  *profile;
OKStateSystem   *stateSystem;
TrialDesc       trial;

@implementation OKStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[OKEndtrialState alloc] init]];
        [self addState:[[OKIdleState alloc] init]];
        [self addState:[[OKIntertrialState alloc] init]];
        [self addState:[[OKStartStimulusState alloc] init]];
        [self addState:[[OKStarttrialState alloc] init]];
        [self addState:[[OKStopState alloc] init]];
        [self addState:[[OKWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OKIdle"] andStopState:[self stateNamed:@"OKStop"]];
        if ([NSDate timeIntervalSinceReferenceDate] - [[NSUserDefaults standardUserDefaults] floatForKey:kOKSavedDate]
                                                                                        > 12 * 60 * 60) {
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOKMinRunTimeS];
            [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOKTotalRunTimeS];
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
    [OKUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.repsPerBlock = 0;
} 

@end
