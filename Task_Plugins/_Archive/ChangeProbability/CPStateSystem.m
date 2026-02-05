//
//  CPStateSystem.m
//  Experiment
//
//  Copyright (c) 2012. All rights reserved.
//

#import "CPStateSystem.h"
#import "CPUtilities.h"

#import "CPBlockedState.h"
#import "CPCueState.h"
#import "CPDelayState.h"
#import "CPEndtrialState.h"
#import "CPFixGraceState.h"
#import "CPFixonState.h"
#import "CPIdleState.h"
#import "CPIntertrialState.h"
#import "CPPostTest.h"
#import "CPPreCueState.h"
#import "CPPreSampleState.h"
#import "CPReactState.h"
#import "CPSaccadeState.h"
#import "CPStarttrialState.h"
#import "CPSampleState.h"
#import "CPStopState.h"
#import "CPTooFastState.h"
#import "CPTestState.h"

long 				eotCode;			// End Of Trial code
long 				extendedEotCode;	// End Of Trial code extended
BOOL 				fixated;
LLEyeWindow			*fixWindow;
BOOL                previousTrialInstruct = NO;
BOOL                previousTrialInvalid = NO;
LLEyeWindow			*respWindows[kStimLocs];
CPStateSystem		*stateSystem;
TrialDesc			trial;
long                trialCount;

@implementation CPStateSystem

- (void)dealloc;
{
	[fixWindow release];
	[respWindows[kLeftLoc] release];
	[respWindows[kRightLoc] release];
	[super dealloc];
}

- (id)init {

	long index;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[CPBlockedState alloc] init] autorelease]];
		[self addState:[[[CPCueState alloc] init] autorelease]];
		[self addState:[[[CPDelayState alloc] init] autorelease]];
		[self addState:[[[CPEndtrialState alloc] init] autorelease]];
		[self addState:[[[CPFixonState alloc] init] autorelease]];
		[self addState:[[[CPFixGraceState alloc] init] autorelease]];
		[self addState:[[[CPIdleState alloc] init] autorelease]];
		[self addState:[[[CPIntertrialState alloc] init] autorelease]];
		[self addState:[[[CPPostTest alloc] init] autorelease]];
		[self addState:[[[CPPreCueState alloc] init] autorelease]];
		[self addState:[[[CPPreSampleState alloc] init] autorelease]];
		[self addState:[[[CPReactState alloc] init] autorelease]];
		[self addState:[[[CPSaccadeState alloc] init] autorelease]];
		[self addState:[[[CPSampleState alloc] init] autorelease]];
		[self addState:[[[CPStarttrialState alloc] init] autorelease]];
		[self addState:[[[CPStopState alloc] init] autorelease]];
		[self addState:[[[CPTestState alloc] init] autorelease]];
		[self addState:[[[CPTooFastState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Idle"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CPFixWindowWidthDegKey]];
		for (index = 0; index < kStimLocs; index++) {
			respWindows[index] = [[LLEyeWindow alloc] init];
			[respWindows[index] setWidthAndHeightDeg:[[task defaults] floatForKey:CPRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		stimType = -1;
    }
    
//    [controller setLogging:YES];
    
    return self;
}

- (BOOL) running {

    return [controller running];
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {			// start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop {										// stop the system

    [controller stop];
}

// Methods related to data events follow:

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long index, state;
		
	for (state = 0; state < kNumStates; state++) {
        blockStatus.doneStates[state] = 0;
    }
    blockStatus.statesDoneThisBlock = 0;
	blockStatus.currentState = rand() % kNumStates;
    NSLog(@"Reset: Set currentState to %ld", blockStatus.currentState);
    trialCount = 0;
	blockStatus.instructsDone = 0;
	blockStatus.blocksDone = 0;
    for (index = 0; index < blockStatus.numChanges; index++) {
        blockStatus.validRepsDone[index] = blockStatus.invalidRepsDone[index] = 0;
    }
	[CPUtilities updateBlockStatus:&blockStatus];
    [rewardAverage clear];
    [task performSelector:@selector(doRewardAverage:) withObject:@""];
    [task performSelector:@selector(doRewardTrial:) withObject:@""];
}

- (void)sampleStimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:5.0 atTime:[LLSystemUtil getTimeS]];
}

- (void)sampleStimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:25.0 atTime:[LLSystemUtil getTimeS]];
}

- (void)testStimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:5.0 atTime:[LLSystemUtil getTimeS]];
}

- (void)testStimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:25.0 atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
    [eventData getBytes:&tries length:sizeof(long)];
}

@end
