//
// OTStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "OTStateSystem.h"
#import "OTEndtrialState.h"
#import "OTIdleState.h"
#import "OTIntertrialState.h"
#import "OTReadyState.h"
#import "OTStartStimulusState.h"
#import "OTStarttrialState.h"
#import "OTStopState.h"
#import "OTUtilities.h"
#import "OTWaitResponseState.h"

#define kFARate     10

OTStateSystem   *stateSystem;
long            trialStartTimeS;

@implementation OTStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the state system's states

        [self addState:[[OTEndtrialState alloc] init]];
        [self addState:[[OTIdleState alloc] init]];
        [self addState:[[OTIntertrialState alloc] init]];
        [self addState:[[OTReadyState alloc] init]];
        [self addState:[[OTStartStimulusState alloc] init]];
        [self addState:[[OTStarttrialState alloc] init]];
        [self addState:[[OTStopState alloc] init]];
        [self addState:[[OTWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"OTIdle"] andStopState:[self stateNamed:@"OTStop"]];
    }
    return self;
}

- (BOOL) running {

    return controller.running;
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop;                                                  // stop the system
{
    [controller stop];
}

@end
