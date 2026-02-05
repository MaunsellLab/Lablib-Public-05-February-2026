//
//  CUStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CUStateSystem.h"
#import "CUUtilityFunctions.h"

#import "CUBlockedState.h"
#import "CUCueState.h"
#import "CUEndtrialState.h"
#import "CUFixGraceState.h"
#import "CUFixonState.h"
#import "CUIdleState.h"
#import "CUIntertrialState.h"
#import "CUFixateState.h"
#import "CUPrestimState.h"
#import "CUReactState.h"
#import "CUSaccadeState.h"
#import "CUStarttrialState.h"
#import "CUStimulate.h"
#import "CUStopState.h"
#import "CUTooFastState.h"
#import "CUDigitalOut.h"

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
NSPoint             fixStartDeg;           // where fixation started
LLEyeWindow			*fixWindow;
BOOL                previousTrialInstruct   = NO;
BOOL                previousTrialInvalid = NO;
LLEyeWindow			*respWindow;
CUStateSystem		*stateSystem;
TrialDesc			trial;
NSTimeInterval      trialEndTimeS;
LLEyeWindow			*wrongWindow;

@implementation CUStateSystem

- (void)dealloc {

    [fixWindow release];
	[respWindow release];
	[wrongWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[CUBlockedState alloc] init] autorelease]];
		[self addState:[[[CUCueState alloc] init] autorelease]];
		[self addState:[[[CUEndtrialState alloc] init] autorelease]];
		[self addState:[[[CUFixonState alloc] init] autorelease]];
		[self addState:[[[CUFixGraceState alloc] init] autorelease]];
		[self addState:[[[CUIdleState alloc] init] autorelease]];
		[self addState:[[[CUIntertrialState alloc] init] autorelease]];
		[self addState:[[[CUStimulate alloc] init] autorelease]];
		[self addState:[[[CUFixateState alloc] init] autorelease]];
		[self addState:[[[CUTooFastState alloc] init] autorelease]];
		[self addState:[[[CUReactState alloc] init] autorelease]];
		[self addState:[[[CUPrestimState alloc] init] autorelease]];
		[self addState:[[[CUSaccadeState alloc] init] autorelease]];
		[self addState:[[[CUStarttrialState alloc] init] autorelease]];
		[self addState:[[[CUStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"CUIdle"] andStopState:[self stateNamed:@"CUStop"]];

		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CUFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CURespWindowWidthDegKey]];
		wrongWindow = [[LLEyeWindow alloc] init];
		[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CURespWindowWidthDegKey]];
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

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long index;
	
	blockStatus.cueState = (rand() % 2) * (kCueStates / 2);
    blockStatus.attendLoc = [CUUtilityFunctions cueStateMapping:blockStatus.cueState];
	[CUUtilityFunctions loadBlockParameters];
	blockStatus.blocksDone = blockStatus.cuesDone = blockStatus.instructDone = 0;
    for (index = 0; index < blockStatus.numChanges; index++) {
        blockStatus.validRepsDone[index] = blockStatus.invalidRepsDone[index] = 0;
    }
    [rewardAverage clear];
    [task performSelector:@selector(doRewardAverage:) withObject:@""];
	[[task dataDoc] putEvent:@"blockStatus" withData:(void *)&blockStatus];
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->oriChangeDeg / [[task defaults] floatForKey:CUMaxDirChangeDegKey];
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
