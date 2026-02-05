//
//  MRStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MRStateSystem.h"
#import "UtilityFunctions.h"

#import "MRBlockedState.h"
#import "MREndtrialState.h"
#import "MRFixGraceState.h"
#import "MRFixonState.h"
#import "MRIdleState.h"
#import "MRIntertrialState.h"
#import "MRFixateState.h"
#import "MRPoststimState.h"
#import "MRStarttrialState.h"
#import "MRStimulate.h"
#import "MRStopState.h"
#import "MRDigitalOut.h"

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
LLEyeWindow			*fixWindow;
MRStateSystem		*stateSystem;
TrialDesc			trial;

@implementation MRStateSystem

- (void)dealloc {

    [fixWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MRBlockedState alloc] init] autorelease]];
		[self addState:[[[MREndtrialState alloc] init] autorelease]];
		[self addState:[[[MRFixateState alloc] init] autorelease]];
		[self addState:[[[MRFixonState alloc] init] autorelease]];
		[self addState:[[[MRFixGraceState alloc] init] autorelease]];
		[self addState:[[[MRIdleState alloc] init] autorelease]];
		[self addState:[[[MRIntertrialState alloc] init] autorelease]];
		[self addState:[[[MRPoststimState alloc] init] autorelease]];
		[self addState:[[[MRStimulate alloc] init] autorelease]];
		[self addState:[[[MRStarttrialState alloc] init] autorelease]];
		[self addState:[[[MRStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"MRIdle"] andStopState:[self stateNamed:@"MRStop"]];

		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MRFixWindowWidthDegKey]];
			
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

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long numCurrents = [[task defaults] integerForKey:MRNumCurrentAmpKey];
	long numPulses = [[task defaults] integerForKey:MRNumElecPulsesKey];
	
	[trialBlock setBlocks:[[task defaults] integerForKey:MRBlockLimitKey]];
	[trialBlock setTrialCount:numCurrents * numPulses];
	[trialBlock reset];
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
	
	baselineValue = 0.1;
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
