//
//  MTANBStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANBStateSystem.h"
#import "UtilityFunctions.h"

#import "MTANBBlockedState.h"
#import "MTANBCueState.h"
#import "MTANBEndtrialState.h"
#import "MTANBFixGraceState.h"
#import "MTANBFixonState.h"
#import "MTANBIdleState.h"
#import "MTANBIntertrialState.h"
#import "MTANBPreCueState.h"
#import "MTANBPrestimState.h"
#import "MTANBReactState.h"
#import "MTANBSaccadeState.h"
#import "MTANBStarttrialState.h"
#import "MTANBStimulate.h"
#import "MTANBStopState.h"

short				attendLoc;
long 				eotCode;			// End Of Trial code
long 				extendedEotCode;	// End Of Trial code extended
BOOL 				fixated;
LLEyeWindow			*fixWindow;
Quest				*q[kNumStates];
LLEyeWindow			*respWindows[kNumStim];
MTANBStateSystem		*stateSystem;
TrialDesc			trial;

@implementation MTANBStateSystem

- (void)dealloc;
{
	long index;
	
	if (questOpen) {
		for (index = 0; index < kNumStates; index++) {
			QuestClose(q[index]);
		}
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

		[self addState:[[[MTANBBlockedState alloc] init] autorelease]];
		[self addState:[[[MTANBCueState alloc] init] autorelease]];
		[self addState:[[[MTANBEndtrialState alloc] init] autorelease]];
		[self addState:[[[MTANBFixonState alloc] init] autorelease]];
		[self addState:[[[MTANBFixGraceState alloc] init] autorelease]];
		[self addState:[[[MTANBIdleState alloc] init] autorelease]];
		[self addState:[[[MTANBIntertrialState alloc] init] autorelease]];
		[self addState:[[[MTANBStimulate alloc] init] autorelease]];
		[self addState:[[[MTANBPreCueState alloc] init] autorelease]];
		[self addState:[[[MTANBPrestimState alloc] init] autorelease]];
		[self addState:[[[MTANBReactState alloc] init] autorelease]];
		[self addState:[[[MTANBSaccadeState alloc] init] autorelease]];
		[self addState:[[[MTANBStarttrialState alloc] init] autorelease]];
		[self addState:[[[MTANBStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Idle"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTANBFixWindowWidthDegKey]];
		for (index = 0; index < kNumStim; index++) {
			respWindows[index] = [[LLEyeWindow alloc] init];
			[respWindows[index] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MTANBRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		stimType = -1;
    }
	for (index = 0; index < kNumStates; index++) {
		q[index] = (Quest *)malloc(sizeof(Quest));
		NSAssert(q[index] != nil, @"MTANStateSystem: failed to allocate memory for q");
	}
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
	Quest *pQ;
		
	for (state = 0; state < kNumStates; state++) {
		pQ = q[state];
		if (questOpen) {
			QuestClose(pQ);
		}
		time((time_t *)&pQ->seed);		// unpredictable seed for the random number generator
		srand(pQ->seed);
		pQ->nConds = 1;					// number of conditions in this state
		pQ->grain = 0.1;					// grain (smallest step) of the test intensity
		pQ->nLevels = 1000;				// number of possible testing intensities
		pQ->nTrials = 250;				// limit on the number of trials per determination (not used?)
		pQ->initialSD = 50; 				// initial standard deviation of the threshold intensity guess
		pQ->nResponses = 2;				// two possible responses (correct/wrong)
		pQ->quantileOrder = NAN;			// request that it be initialized by QuestOpen()
		pQ->fakeIt = NO;					// real data, not simulations by the quest routines
		pQ->function = WeibullPResponse;	// we're fitting a Weibull function
		pQ->beta = 5.0;					// Parameters for 2AFC psychometric function
		pQ->gamma = 0.5;
		pQ->delta = 0.01;
		pQ->epsilon = NAN;				// Request epsilon to be set automatically
//		q_findIntensity(kThresholdCriterion, pQ->function, 1, &pQ->epsilon, pQ->beta, 
		q_findIntensity([[task defaults] floatForKey:[NSString stringWithFormat:@"MTANBQuest%ldCriterion", state]], 
						pQ->function, 1, &pQ->epsilon, pQ->beta, pQ->gamma, pQ->delta, 0);
		pQ->guess[0] = [[task defaults] floatForKey:MTANBQuestGuessDegKey];
		QuestOpen(pQ);
	}
	questOpen = YES;
	
	for (state = 0; state < kNumStates; state++) {
		for (c0 = 0; c0 < kMaxContrasts; c0++) {
			for (c1 = 0; c1 < kMaxContrasts; c1++) {
				stimDone[state][c0][c1] = 0;
			}
		}
		blockStatus.doneStates[state] = 0;
	}
	blockStatus.attendState = rand() % kNumStates;
	blockStatus.attendLoc = MIN(blockStatus.attendState, 2);	// attendState 2-4 are loc 2
	blockStatus.instructsDone = 0;
	blockStatus.statesDoneThisBlock = 0;
	blockStatus.blocksDone = 0;
	updateBlockStatus();
    [rewardAverage clear];
    [task performSelector:@selector(doRewardAverage:) withObject:@""];
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
//	normalizedValue = pSD->contrastsPC[kInGabor0] / [[task defaults] floatForKey:MTANBMaxContrastKey];
//    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimDesc(pSD) atTime:[LLSystemUtil getTimeS]];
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
