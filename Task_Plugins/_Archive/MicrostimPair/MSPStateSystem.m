//
//  MSPStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPStateSystem.h"
#import "UtilityFunctions.h"

#import "MSPBlockedState.h"
#import "MSPEndtrialState.h"
#import "MSPFixGraceState.h"
#import "MSPFixonState.h"
#import "MSPGapState.h"
#import "MSPIdleState.h"
#import "MSPIntertrialState.h"
#import "MSPPoststimState.h"
#import "MSPPrestimState.h"
#import "MSPReactState.h"
#import "MSPSaccadeState.h"
#import "MSPStartState.h"
#import "MSPStarttrialState.h"
#import "MSPIntervalOneState.h"
#import "MSPIntervalTwoState.h"
#import "MSPStopState.h"
#import "MSPTargetsOnState.h"

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
BOOL					leverIsDown;
LLEyeWindow				*respWindows[kIntervals];
MSPStateSystem			*stateSystem;
long					stimulusCorrects[kIntervals][kMaxLevels][kMaxLevels];
long					stimulusTotals[kIntervals][kMaxLevels][kMaxLevels];
TrialDesc				trial;

@implementation MSPStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindows[kFirstInterval] release];
	[respWindows[kSecondInterval] release];
	[trialBlock release];
    [super dealloc];
}

- (id)init {

	long interval;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MSPBlockedState alloc] init] autorelease]];
		[self addState:[[[MSPEndtrialState alloc] init] autorelease]];
		[self addState:[[[MSPFixonState alloc] init] autorelease]];
		[self addState:[[[MSPFixGraceState alloc] init] autorelease]];
		[self addState:[[[MSPGapState alloc] init] autorelease]];
		[self addState:[[[MSPIdleState alloc] init] autorelease]];
		[self addState:[[[MSPIntertrialState alloc] init] autorelease]];
		[self addState:[[[MSPIntervalOneState alloc] init] autorelease]];
		[self addState:[[[MSPIntervalTwoState alloc] init] autorelease]];
		[self addState:[[[MSPPoststimState alloc] init] autorelease]];
		[self addState:[[[MSPPrestimState alloc] init] autorelease]];
		[self addState:[[[MSPReactState alloc] init] autorelease]];
		[self addState:[[[MSPSaccadeState alloc] init] autorelease]];
		[self addState:[[[MSPStartState alloc] init] autorelease]];
		[self addState:[[[MSPStarttrialState alloc] init] autorelease]];
		[self addState:[[[MSPStopState alloc] init] autorelease]];
		[self addState:[[[MSPTargetsOnState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSPFixWindowWidthDegKey]];
		for (interval = kFirstInterval; interval < kIntervals; interval++) {
			respWindows[interval] = [[LLEyeWindow alloc] init];
			[respWindows[interval] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MSPRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		trialBlock = [[LLTrialBlock alloc] 
				initWithTrialCount:[[task defaults] integerForKey:MSP0ContrastsKey]
				triesCount:[[task defaults] integerForKey:MSPTriesKey]
				blockCount:[[task defaults] integerForKey:MSPBlockLimitKey]];
		stimType = -1;
    }
    return self;
}

- (BOOL) running {

    return [controller running];
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {			// start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop;												// stop the system
{
    [controller stop];
}

// Methods related to data events follow:

// Respond to a change in the number of blocks

- (void) blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long limit;
	
	[eventData getBytes:&limit];
	[trialBlock setBlocks:limit];
}

- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimParams stimParams[kMaxStim];
	
	if (stimType >= 0 && stimType == kVisualStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams[0].levels * stimParams[1].levels];
		[trialBlock reset];
	}
}

- (void) currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimParams stimParams[kMaxStim];
	
	if (stimType >= 0 && stimType == kElectricalStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams[0].levels * stimParams[1].levels];
		[trialBlock reset];
	}
}

// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newStimType;
	StimParams *pStimParams;
	
	[eventData getBytes:&newStimType];
    if (stimType != newStimType) {
        stimType = newStimType;
		pStimParams = getStimParams(stimType);
        [trialBlock setTrialCount:pStimParams[0].levels * pStimParams[1].levels];
		[trialBlock reset];
	}
}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[trialBlock reset];
	
// The indirect way of calling reset in the end trial state is used to avoid a circularity
// in header files refrences.

	[[[task stateSystem] stateNamed:@"Endtrial"] performSelector:@selector(reset)];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries];
	[trialBlock setTriesCount:tries];
}

@end
