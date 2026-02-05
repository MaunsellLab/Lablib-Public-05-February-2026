//
// ABStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "ABStateSystem.h"
#import "ABUtilities.h"
#import "Blink.h"
#import <Lablib/LLSystemUtil.h>
#import "ABEndtrialState.h"
#import "ABIdleState.h"
#import "ABStartStimState.h"
#import "ABStopState.h"

#define kAlpha          30.0
#define kBeta           5.0
#define kMaxPrefRateHz  100.0
#define kMaxNullRateHz  10.0
#define kSpontRateHz    5.0

@interface ABStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];
long lastRFStimOnIndex = -1;
double lastStimOnTimeS = -1;

@implementation ABStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[ABEndtrialState alloc] init]];
        [self addState:[[ABIdleState alloc] init]];
        [self addState:[[ABStartStimState alloc] init]];
        [self addState:[[ABStopState alloc] init]];
        [self setStartState:[self stateNamed:@"ABIdle"] andStopState:[self stateNamed:@"ABStop"]];
    }
    return self;
}

- (BOOL)running;
{
    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS;            // start the system running
{
    return [controller startWithCheckIntervalMS:checkMS];
}

- (void)stop;
{
    [controller stop];
}

// MARK: Lablib event handlers

@end
