//
//  MTANStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANStateSystem.h"
#import "UtilityFunctions.h"

#import "MTANBlockedState.h"
#import "MTANCueState.h"
#import "MTANEndtrialState.h"
#import "MTANFixGraceState.h"
#import "MTANFixonState.h"
#import "MTANIdleState.h"
#import "MTANIntertrialState.h"
#import "MTANPreCueState.h"
#import "MTANPrestimState.h"
#import "MTANReactState.h"
#import "MTANSaccadeState.h"
#import "MTANStarttrialState.h"
#import "MTANStimulate.h"
#import "MTANStopState.h"

short				attendLoc;
long 				eotCode;			// End Of Trial code
long 				extendedEotCode;	// End Of Trial code extended
BOOL 				fixated;
LLEyeWindow			*fixWindow;
Quest				*q;
LLEyeWindow			*respWindows[kNumStim];
MTANStateSystem		*stateSystem;
TrialDesc			trial;

@implementation MTANStateSystem

- (void)dealloc;
 {	 
	 if (questOpen) {
		 QuestClose(q);
		 questOpen = NO;
	 }
	 [fixWindow release];
	[respWindows[0] release];
	[respWindows[1] release];
	[super dealloc];
}

- (id)init {

	long index;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MTANBlockedState alloc] init] autorelease]];
		[self addState:[[[MTANCueState alloc] init] autorelease]];
		[self addState:[[[MTANEndtrialState alloc] init] autorelease]];
		[self addState:[[[MTANFixonState alloc] init] autorelease]];
		[self addState:[[[MTANFixGraceState alloc] init] autorelease]];
		[self addState:[[[MTANIdleState alloc] init] autorelease]];
		[self addState:[[[MTANIntertrialState alloc] init] autorelease]];
		[self addState:[[[MTANStimulate alloc] init] autorelease]];
		[self addState:[[[MTANPreCueState alloc] init] autorelease]];
		[self addState:[[[MTANPrestimState alloc] init] autorelease]];
		[self addState:[[[MTANReactState alloc] init] autorelease]];
		[self addState:[[[MTANSaccadeState alloc] init] autorelease]];
		[self addState:[[[MTANStarttrialState alloc] init] autorelease]];
		[self addState:[[[MTANStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Idle"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTANFixWindowWidthDegKey]];
		for (index = 0; index < kNumStim; index++) {
			respWindows[index] = [[LLEyeWindow alloc] init];
			[respWindows[index] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MTANRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		stimType = -1;
    }
	q = (Quest *)malloc(sizeof(Quest));
	NSAssert(q != nil, @"MMSStateSystem: failed to allocate memory for q");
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

- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimParams stimParams;
	
	if (stimType >= 0) {
		[eventData getBytes:&stimParams];
	}
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long state, c0, c1;
		
	if (questOpen) {
		QuestClose(q);
	}
	time((time_t *)&q->seed);		// unpredictable seed for the random number generator
	srand(q->seed);
	q->nConds = kAttendStates;		// number of conditions in this experiment
	q->grain = 0.1;					// grain (smallest step) of the test intensity
	q->nLevels = 1000;				// number of possible testing intensities
	q->nTrials = 250;				// limit on the number of trials per determination (not used?)
	q->initialSD = 50; 				// initial standard deviation of the threshold intensity guess
	q->nResponses = 2;				// two possible responses (correct/wrong)
	q->quantileOrder = NAN;			// request that it be initialized by QuestOpen()
	q->fakeIt = NO;					// real data, not simulations by the quest routines
	q->function = WeibullPResponse;	// we're fitting a Weibull function
	q->beta = 5.0;					// Parameters for 2AFC psychometric function
	q->gamma = 0.5;
	q->delta = 0.01;
	q->epsilon = NAN;				// Request epsilon to be set automatically
	q_findIntensity(kThresholdCriterion, q->function, 1, &q->epsilon, q->beta, 
										q->gamma, q->delta, 0);
	for (state = 0; state < kAttendStates; state++) {
		q->guess[state] = [[task defaults] floatForKey:MTANQuestGuessDegKey];
	}	
	QuestOpen(q);
	questOpen = YES;
	for (state = 0; state < kAttendStates; state++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				stimDone[state][c0][c1] = 0;
			}
		}
		blockStatus.doneStates[state] = 0;
	}
	blockStatus.attendState = rand() % kAttendStates;
	blockStatus.attendLoc = MIN(blockStatus.attendState, 2);	// attendState 2-4 are loc 2
	blockStatus.instructsDone = 0;
	blockStatus.statesDoneThisBlock = 0;
	blockStatus.blocksDone = 0;
	updateBlockStatus();
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	normalizedValue = pSD->contrastsPC[kPreferredGabor] / [[task defaults] floatForKey:MTANMaxContrastKey];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries];
}

@end
