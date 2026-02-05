//
//  MSSStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSSStateSystem.h"
#import "UtilityFunctions.h"

#import "MSSBlockedState.h"
#import "MSSEndtrialState.h"
#import "MSSFixGraceState.h"
#import "MSSFixonState.h"
#import "MSSGapState.h"
#import "MSSIdleState.h"
#import "MSSIntertrialState.h"
#import "MSSPoststimState.h"
#import "MSSPrestimState.h"
#import "MSSReactState.h"
#import "MSSSaccadeState.h"
#import "MSSStartState.h"
#import "MSSStarttrialState.h"
#import "MSSIntervalOneState.h"
#import "MSSIntervalTwoState.h"
#import "MSSStopState.h"
#import "MSSTargetsOnState.h"

#define kThresholdCriterion	0.82

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
BOOL					leverIsDown;
Quest					*q;
LLEyeWindow				*respWindows[kIntervals];
MSSStateSystem			*stateSystem;
TrialDesc				trial;

@implementation MSSStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindows[kFirst] release];
	[respWindows[kSecond] release];
	if (questOpen) {
		QuestClose(q);
		questOpen = NO;
	}
	free(q);
    [super dealloc];
}

- (id)init {

	long interval;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MSSBlockedState alloc] init] autorelease]];
		[self addState:[[[MSSEndtrialState alloc] init] autorelease]];
		[self addState:[[[MSSFixonState alloc] init] autorelease]];
		[self addState:[[[MSSFixGraceState alloc] init] autorelease]];
		[self addState:[[[MSSGapState alloc] init] autorelease]];
		[self addState:[[[MSSIdleState alloc] init] autorelease]];
		[self addState:[[[MSSIntertrialState alloc] init] autorelease]];
		[self addState:[[[MSSIntervalOneState alloc] init] autorelease]];
		[self addState:[[[MSSIntervalTwoState alloc] init] autorelease]];
		[self addState:[[[MSSPoststimState alloc] init] autorelease]];
		[self addState:[[[MSSPrestimState alloc] init] autorelease]];
		[self addState:[[[MSSReactState alloc] init] autorelease]];
		[self addState:[[[MSSSaccadeState alloc] init] autorelease]];
		[self addState:[[[MSSStartState alloc] init] autorelease]];
		[self addState:[[[MSSStarttrialState alloc] init] autorelease]];
		[self addState:[[[MSSStopState alloc] init] autorelease]];
		[self addState:[[[MSSTargetsOnState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSSFixWindowWidthDegKey]];
		for (interval = kFirst; interval < kIntervals; interval++) {
			respWindows[interval] = [[LLEyeWindow alloc] init];
			[respWindows[interval] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MSSRespWindowWidthDegKey]];
		}

		stimType = -1;

// Allocate the quest structure

		q = (Quest *)malloc(sizeof(Quest));
		NSAssert(q != nil, @"MMSStateSystem: failed to allocate memory for q");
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

- (void) contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kVisualStimulus) {
        [eventData getBytes:&stimParams length:sizeof(stimParams)];
	}
}

- (void) currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kElectricalStimulus) {
		[eventData getBytes:&stimParams length:sizeof(stimParams)];
	}
}

// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long newStimType;
	
	[eventData getBytes:&newStimType length:sizeof(newStimType)];
    if (stimType != newStimType) {
        stimType = newStimType;
	}
}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long condition;

// Reset the QUEST parameters

	if (questOpen) {
		QuestClose(q);
		questOpen = NO;
	}
	time((time_t *)&q->seed);		// unpredictable seed for the random number generator
	srand((unsigned int)q->seed);
	q->nConds = 1;					// one condition in this experiment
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
	q_findIntensity(kThresholdCriterion, q->function, 1, &q->epsilon, q->beta, q->gamma, q->delta, 0);
	for (condition = 0; condition < q->nConds; condition++) {
		q->guess[condition] = [[task defaults] floatForKey:MSSThresholdGuessKey];
	}	
	QuestOpen(q);
	questOpen = YES;
	NSLog(@"StateSystem reset");
	
// The indirect way of calling reset in the end trial state is used to avoid a circularity
// in header files refrences.

	[[[task stateSystem] stateNamed:@"Endtrial"] performSelector:@selector(reset)];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries length:sizeof(tries)];
}

@end
