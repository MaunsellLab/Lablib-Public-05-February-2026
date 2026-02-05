//
//  MTFStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTFStateSystem.h"
#import "UtilityFunctions.h"

#import "MTFBlockedState.h"
#import "MTFCueState.h"
#import "MTFEndtrialState.h"
#import "MTFFixGraceState.h"
#import "MTFFixonState.h"
#import "MTFIdleState.h"
#import "MTFIntertrialState.h"
#import "MTFPreCueState.h"
#import "MTFPrestimState.h"
#import "MTFBreakState.h"
#import "MTFReactState.h"
#import "MTFSaccadeState.h"
#import "MTFStarttrialState.h"
#import "MTFStimulate.h"
#import "MTFStopState.h"

#define kThresholdCriterion	0.6321

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
LLEyeWindow			*fixWindow;
Quest				*q;
LLEyeWindow			*respWindow;
TrialDesc			trial;

@implementation MTFStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindow release];
	if (questOpen) {
		QuestClose(q);
		questOpen = NO;
	}
	free(q);
    [super dealloc];
}

- (id)init {
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MTFBlockedState alloc] init] autorelease]];
		[self addState:[[[MTFCueState alloc] init] autorelease]];
		[self addState:[[[MTFEndtrialState alloc] init] autorelease]];
		[self addState:[[[MTFFixonState alloc] init] autorelease]];
		[self addState:[[[MTFFixGraceState alloc] init] autorelease]];
		[self addState:[[[MTFIdleState alloc] init] autorelease]];
		[self addState:[[[MTFIntertrialState alloc] init] autorelease]];
		[self addState:[[[MTFStimulate alloc] init] autorelease]];
		[self addState:[[[MTFPreCueState alloc] init] autorelease]];
		[self addState:[[[MTFPrestimState alloc] init] autorelease]];
		[self addState:[[[MTFBreakState alloc] init] autorelease]];		
		[self addState:[[[MTFReactState alloc] init] autorelease]];
		[self addState:[[[MTFSaccadeState alloc] init] autorelease]];
		[self addState:[[[MTFStarttrialState alloc] init] autorelease]];
		[self addState:[[[MTFStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"MTFIdle"] andStopState:[self stateNamed:@"MTFStop"]];
		[self->controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTFFixWindowWidthDegKey]];
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MTFRespWindowWidthDegKey]];

		// Allocate the quest structure
		
		q = (Quest *)malloc(sizeof(Quest));
		NSAssert(q != nil, @"MTFSStateSystem: failed to allocate memory for q");

		// Initialize the trialBlock that keeps track of trials and blocks

		stimType = -1;
   }
    return self;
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
	long cPref, cNull, condition;
	
	blockStatus.dirsPerBlock = (([[task defaults] integerForKey:MTFExpTypeKey] == kExpAttend) ? 2 : 1);
	blockStatus.instructsDone = blockStatus.dirsDoneThisBlock = blockStatus.blocksDone = 0;
	for (cPref = 0; cPref < kMaxContrasts; cPref++) {
		for (cNull = 0; cNull < kMaxContrasts; cNull++) {
			stimDone[cPref][cNull] = 0;
		}
	}
	directionIndex = rand() % 2;	// select one of the two directions at random
	updateBlockStatus();

	// Reset the QUEST parameters
	
	if (questOpen) {
		QuestClose(q);
		questOpen = NO;
	}
	time((time_t *)&q->seed);		// unpredictable seed for the random number generator
	srand(q->seed);
	q->nConds = 1;					// one condition in this experiment
	q->grain = 0.1;					// grain (smallest step) of the test intensity
	q->nLevels = 1000;				// number of possible testing intensities
	q->nTrials = 5000;				// limit on the number of trials per determination
	q->initialSD = 20; 				// initial standard deviation of the threshold intensity guess
	q->nResponses = 2;				// two possible responses (correct/wrong)
	q->quantileOrder = NAN;			// request that it be initialized by QuestOpen()
	q->fakeIt = NO;					// real data, not simulations by the quest routines
	q->function = WeibullPResponse;	// we're fitting a Weibull function
	q->beta = 5.0;					// Parameters for 2AFC psychometric function
	q->gamma = 0.05;
	q->delta = 0.05;
	q->epsilon = NAN;				// Request epsilon to be set automatically
	q_findIntensity(kThresholdCriterion, q->function, 1, &q->epsilon, q->beta, q->gamma, q->delta, 0);
	for (condition = 0; condition < q->nConds; condition++) {
		q->guess[condition] = ([[task defaults] floatForKey:MTFExpTypeKey] == kExpAttend) ?
				[[task defaults] floatForKey:MTFDirThresholdGuessKey] : 
				[[task defaults] floatForKey:MTFCohThresholdGuessPCKey];
	}	
	QuestOpen(q);
	questOpen = YES;
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float pContrast, nContrast;
	float maxContrastPC = [[task defaults] floatForKey:MTFMaxContrastKey];
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	pContrast = pSD->contrastPreferredPC / maxContrastPC;
	nContrast = pSD->contrastNullPC / maxContrastPC;
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(trial.directionIndex, pContrast, nContrast) 
					atTime:[LLSystemUtil getTimeS]];
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0, 0.0, 0.0) atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries];
}

@end
