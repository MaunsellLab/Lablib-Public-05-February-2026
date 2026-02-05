//
// PRFStateSystem.m
// PlaidRFMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "PRFStateSystem.h"

#import "PRFEndtrialState.h"
#import "PRFIdleState.h"
#import "PRFIntertrialState.h"
#import "PRFPrestimState.h"
#import "PRFPoststimState.h"
#import "PRFStarttrialState.h"
#import "PRFStimulateState.h"

EOTType             eotCode;            // End Of Trial code
PRFStateSystem      *stateSystem;
TrialDesc           trial;

@implementation PRFStateSystem

// create & initialize the state system's states

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        [self addState:[[PRFEndtrialState alloc] init]];
        [self addState:[[PRFIdleState alloc] init]];
        [self addState:[[PRFIntertrialState alloc] init]];
        [self addState:[[PRFStimulateState alloc] init]];
        [self addState:[[PRFPrestimState alloc] init]];
        [self addState:[[PRFPoststimState alloc] init]];
        [self addState:[[PRFStarttrialState alloc] init]];
        [self setStartState:[self stateNamed:@"PRFIdle"] andStopState:nil];
    }
    return self;
}

@end
