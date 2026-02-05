//
// POStateSystem.m
//
// Copyright 2006-2025 All rights reserved.
//

#import "POStateSystem.h"
#import "POEndtrialState.h"
#import "POIdleState.h"
#import "POIntertrialState.h"
#import "POReadyState.h"
#import "POStartStimulusState.h"
#import "POStarttrialState.h"
#import "POStopState.h"
#import "POUtilities.h"
#import "PORewardDelayState.h"

TrialDesc       trial;
long            trialStartTimeS;

@implementation POStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // create & initialize the state system's states
        [self addState:[[POEndtrialState alloc] init]];
        [self addState:[[POIdleState alloc] init]];
        [self addState:[[POIntertrialState alloc] init]];
        [self addState:[[POReadyState alloc] init]];
        [self addState:[[PORewardDelayState alloc] init]];
        [self addState:[[POStartStimulusState alloc] init]];
        [self addState:[[POStarttrialState alloc] init]];
        [self addState:[[POStopState alloc] init]];
        [self setStartState:[self stateNamed:@"POIdle"] andStopState:[self stateNamed:@"POStop"]];
    }
    return self;
}

- (BOOL)running;
{
    return controller.running;
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS;           // start the system running
{
    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop;                                        // stop the system
{
    [controller stop];
}

// Methods related to data events follow:

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [POUtilities resetBlockStatus];
    [POUtilities updateBlockStatus];
    task.trialCounter = 0;
}

@end
