//
//  OSStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "OSStateSystem.h"
#import "UtilityFunctions.h"

#import "OSBlockedState.h"
#import "OSEndtrialState.h"
#import "OSFixGraceState.h"
#import "OSFixonState.h"
#import "OSGapState.h"
#import "OSIdleState.h"
#import "OSIntertrialState.h"
#import "OSPoststimState.h"
#import "OSPrestimState.h"
#import "OSReactState.h"
#import "OSSaccadeState.h"
#import "OSStartState.h"
#import "OSStarttrialState.h"
#import "OSIntervalOneState.h"
#import "OSIntervalTwoState.h"
#import "OSStopState.h"
#import "OSTargetsOnState.h"

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
BOOL					leverIsDown;
LLEyeWindow				*respWindows[kIntervals];
OSStateSystem			*stateSystem;
TrialDesc				trial;

@implementation OSStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindows[kFirst] release];
	[respWindows[kSecond] release];
	[trialBlock release];
    [super dealloc];
}

- (id)init {

	long interval;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[OSBlockedState alloc] init] autorelease]];
		[self addState:[[[OSEndtrialState alloc] init] autorelease]];
		[self addState:[[[OSFixonState alloc] init] autorelease]];
		[self addState:[[[OSFixGraceState alloc] init] autorelease]];
		[self addState:[[[OSGapState alloc] init] autorelease]];
		[self addState:[[[OSIdleState alloc] init] autorelease]];
		[self addState:[[[OSIntertrialState alloc] init] autorelease]];
		[self addState:[[[OSIntervalOneState alloc] init] autorelease]];
		[self addState:[[[OSIntervalTwoState alloc] init] autorelease]];
		[self addState:[[[OSPoststimState alloc] init] autorelease]];
		[self addState:[[[OSPrestimState alloc] init] autorelease]];
		[self addState:[[[OSReactState alloc] init] autorelease]];
		[self addState:[[[OSSaccadeState alloc] init] autorelease]];
		[self addState:[[[OSStartState alloc] init] autorelease]];
		[self addState:[[[OSStarttrialState alloc] init] autorelease]];
		[self addState:[[[OSStopState alloc] init] autorelease]];
		[self addState:[[[OSTargetsOnState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OSFixWindowWidthDegKey]];
		for (interval = kFirst; interval < kIntervals; interval++) {
			respWindows[interval] = [[LLEyeWindow alloc] init];
			[respWindows[interval] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:OSRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		trialBlock = [[LLTrialBlock alloc] 
				initWithTrialCount:[[task defaults] integerForKey:OSContrastsKey]
				triesCount:[[task defaults] integerForKey:OSTriesKey]
				blockCount:[[task defaults] integerForKey:OSBlockLimitKey]];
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

- (void) stop {										// stop the system

    [controller stop];
}

// Methods related to data events follow:

// Respond to a change in the number of blocks

- (void) blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long limit;
	
	[eventData getBytes:&limit];
	[trialBlock setBlocks:limit];
}

- (void) contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kVisualStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams.levels];
		[trialBlock reset];
	}
}

- (void) currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kElectricalStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams.levels];
		[trialBlock reset];
	}
}

- (void) opticalStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {
	
	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kOpticalStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams.levels];
		[trialBlock reset];
	}
}

// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long newStimType;
	StimParams *pStimParams;
	
	[eventData getBytes:&newStimType];
    if (stimType != newStimType) {
        stimType = newStimType;
		pStimParams = getStimParams(stimType);
        [trialBlock setTrialCount:pStimParams->levels];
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
