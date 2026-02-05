//
//  OCStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OCStateSystem.h"
#import "UtilityFunctions.h"

#import "OCBlockedState.h"
#import "OCCueState.h"
#import "OCEndtrialState.h"
#import "OCFixGraceState.h"
#import "OCFixonState.h"
#import "OCIdleState.h"
#import "OCIntertrialState.h"
#import "OCFixateState.h"
#import "OCPrestimState.h"
#import "OCReactState.h"
#import "OCSaccadeState.h"
#import "OCStarttrialState.h"
#import "OCStimulate.h"
#import "OCStopState.h"
#import "OCTooFastState.h"
#import "OCDigitalOut.h"

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
NSPoint             fixStartDeg;           // where fixation started
LLEyeWindow			*fixWindow;
BOOL                previousTrialInstruct = NO;
BOOL                previousTrialInvalid = NO;
LLEyeWindow			*respWindow;
OCStateSystem		*stateSystem;
TrialDesc			trial;
NSTimeInterval      trialEndTimeS;
LLEyeWindow			*wrongWindow;

@implementation OCStateSystem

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

		[self addState:[[[OCBlockedState alloc] init] autorelease]];
		[self addState:[[[OCCueState alloc] init] autorelease]];
		[self addState:[[[OCEndtrialState alloc] init] autorelease]];
		[self addState:[[[OCFixonState alloc] init] autorelease]];
		[self addState:[[[OCFixGraceState alloc] init] autorelease]];
		[self addState:[[[OCIdleState alloc] init] autorelease]];
		[self addState:[[[OCIntertrialState alloc] init] autorelease]];
		[self addState:[[[OCStimulate alloc] init] autorelease]];
		[self addState:[[[OCFixateState alloc] init] autorelease]];
		[self addState:[[[OCTooFastState alloc] init] autorelease]];
		[self addState:[[[OCReactState alloc] init] autorelease]];
		[self addState:[[[OCPrestimState alloc] init] autorelease]];
		[self addState:[[[OCSaccadeState alloc] init] autorelease]];
		[self addState:[[[OCStarttrialState alloc] init] autorelease]];
		[self addState:[[[OCStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"OCIdle"] andStopState:[self stateNamed:@"OCStop"]];

		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
		wrongWindow = [[LLEyeWindow alloc] init];
		[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:OCRespWindowWidthDegKey]];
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
	long index, taskIndex;
    SEL selector = NSSelectorFromString(@"doRewardAverage:");
	
	blockStatus.attendLoc = rand() % 2;
	trial.taskType = blockStatus.taskType = rand() % 2;
	loadBlockParameters();
	blockStatus.blocksDone = blockStatus.tasksDone = blockStatus.sidesDone = blockStatus.instructDone = 0;
    for (taskIndex = 0; taskIndex < kTasks; taskIndex++) {
        for (index = 0; index < blockStatus.numChanges[taskIndex]; index++) {
            blockStatus.validRepsDone[taskIndex][index] = blockStatus.invalidRepsDone[taskIndex][index] = 0;
        }
    }
    [rewardAverage clear];
    [task performSelector:selector withObject:@""];
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->oriChangeDeg / [[task defaults] floatForKey:OCMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
    [eventData getBytes:&tries length:sizeof(tries)];
}

@end
