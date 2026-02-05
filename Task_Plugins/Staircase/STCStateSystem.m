//
// STCStateSystem.m
//
// Copyright 2018-2026. All rights reserved.
//

#import "STCStateSystem.h"
#import "STCCloseTrialState.h"
#import "STCEndtrialState.h"
#import "STCIdleState.h"
#import "STCIntertrialState.h"
#import "STCReadyState.h"
#import "STCStartStimulusState.h"
#import "STCStarttrialState.h"
#import "STCStopState.h"
#import "STCUtilities.h"
#import "STCWaitResponseState.h"

#define kFARate     10

long            currentStimType;
long            eotCode;            // End Of Trial code
BOOL            waitingForQuench;
STCStateSystem  *stateSystem;
TrialDesc       STCTrial;
long            trialStartTimeS;

@implementation STCStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[STCCloseTrialState alloc] init]];
        [self addState:[[STCEndtrialState alloc] init]];
        [self addState:[[STCIdleState alloc] init]];
        [self addState:[[STCIntertrialState alloc] init]];
        [self addState:[[STCReadyState alloc] init]];
        [self addState:[[STCStartStimulusState alloc] init]];
        [self addState:[[STCStarttrialState alloc] init]];
        [self addState:[[STCStopState alloc] init]];
        [self addState:[[STCWaitResponseState alloc] init]];
        [self setStartState:[self stateNamed:@"STCIdle"] andStopState:[self stateNamed:@"STCStop"]];        
   }
    return self;
}

- (BOOL)running {

    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void)stop;
{                                        // stop the system
    [controller stop];
}

// MARK: Lablib event handlers

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    Quest *pQ = task.q;

    QuestClose(pQ);
    [STCUtilities initializeQuest];
    QuestOpen(pQ);
    [STCUtilities updateBlockStatus];
    task.trialCounter = 0;
}

@end
