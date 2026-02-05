//
//  DCStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCStateSystem.h"
#import "UtilityFunctions.h"

#import "DCBlockedState.h"
#import "DCEndtrialState.h"
#import "DCFixGraceState.h"
#import "DCFixonState.h"
#import "DCIdleState.h"
#import "DCIntertrialState.h"
#import "DCFixateState.h"
#import "DCReactState.h"
#import "DCSaccadeState.h"
#import "DCStarttrialState.h"
#import "DCStimulate.h"
#import "DCStopState.h"
#import "DCTooFastState.h"

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
LLEyeWindow			*fixWindow;
LLEyeWindow			*respWindows;
DCStateSystem		*stateSystem;
TrialDesc			trial;

@implementation DCStateSystem

- (void)dealloc {

    [fixWindow release];
	[respWindows release];
    [super dealloc];
}

- (id)init {
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[DCBlockedState alloc] init] autorelease]];
		[self addState:[[[DCEndtrialState alloc] init] autorelease]];
		[self addState:[[[DCFixonState alloc] init] autorelease]];
		[self addState:[[[DCFixGraceState alloc] init] autorelease]];
		[self addState:[[[DCIdleState alloc] init] autorelease]];
		[self addState:[[[DCIntertrialState alloc] init] autorelease]];
		[self addState:[[[DCStimulate alloc] init] autorelease]];
		[self addState:[[[DCFixateState alloc] init] autorelease]];
		[self addState:[[[DCTooFastState alloc] init] autorelease]];
		[self addState:[[[DCReactState alloc] init] autorelease]];
		[self addState:[[[DCSaccadeState alloc] init] autorelease]];
		[self addState:[[[DCStarttrialState alloc] init] autorelease]];
		[self addState:[[[DCStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"DCIdle"] andStopState:[self stateNamed:@"DCStop"]];
		[controller setLogging:YES];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:DCFixWindowWidthDegKey]];
			
		respWindows = [[LLEyeWindow alloc] init];
		[respWindows setWidthAndHeightDeg:[[task defaults] floatForKey:DCRespWindowWidthDegKey]];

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

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long index;
	BlockStatus *pSettings = getBlockStatus();
	
	blockStatus.changes = pSettings->changes;
	for (index = 0; index < blockStatus.changes; index++) {
		blockStatus.directionChangeDeg[index] = pSettings->directionChangeDeg[index];
		blockStatus.repetitions[index] = pSettings->repetitions[index];
		blockStatus.repetitionsDone[index] = 0;
	}
	blockStatus.blockLimit = [[task defaults] integerForKey:DCBlockLimitKey];
	blockStatus.blocksDone = 0;
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->directionChangeDeg / [[task defaults] floatForKey:DCMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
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
