//
//  DCTUNStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DCTUNStateSystem.h"
#import "UtilityFunctions.h"

#import "DCTUNBlockedState.h"
#import "DCTUNEndtrialState.h"
#import "DCTUNFixGraceState.h"
#import "DCTUNFixonState.h"
#import "DCTUNIdleState.h"
#import "DCTUNIntertrialState.h"
#import "DCTUNPrestimState.h"
#import "DCTUNStarttrialState.h"
#import "DCTUNStimulate.h"
#import "DCTUNStopState.h"
#import "DCTUNWaitFixateState.h"

short				attendLoc;
long 				eotCode;			// End Of Trial code
BOOL 				fixated;
LLEyeWindow			*fixWindow;
DCTUNStateSystem		*stateSystem;
TrialDesc			trial;

@implementation DCTUNStateSystem

- (void)dealloc;
 {
    [fixWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[DCTUNBlockedState alloc] init] autorelease]];
		[self addState:[[[DCTUNEndtrialState alloc] init] autorelease]];
		[self addState:[[[DCTUNFixonState alloc] init] autorelease]];
		[self addState:[[[DCTUNFixGraceState alloc] init] autorelease]];
		[self addState:[[[DCTUNIdleState alloc] init] autorelease]];
		[self addState:[[[DCTUNIntertrialState alloc] init] autorelease]];
		[self addState:[[[DCTUNStimulate alloc] init] autorelease]];
		[self addState:[[[DCTUNPrestimState alloc] init] autorelease]];
		[self addState:[[[DCTUNStarttrialState alloc] init] autorelease]];
		[self addState:[[[DCTUNStopState alloc] init] autorelease]];
		[self addState:[[[DCTUNWaitFixateState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Idle"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:DCTUNFixWindowWidthDegKey]];

// Initialize the trialBlock that keeps track of trials and blocks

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

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long contrast;
	
	for (contrast = 0; contrast < kMaxSteps; contrast++) {
		stimDone[contrast] = 0;
	}
	blockStatus.blocksDone = 0;
	blockStatus.blockLimit = [[task defaults] integerForKey:DCTUNBlockLimitKey];
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	

	normalizedValue = pSD->testValue / [[task defaults] floatForKey:DCTUNMaxValueKey];
 //   [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
    [[task synthDataDevice] setSpikeRateHz:50.0 atTime:[LLSystemUtil getTimeS]];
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
