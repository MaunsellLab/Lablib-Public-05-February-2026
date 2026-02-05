//
//  CRStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CRStateSystem.h"
#import "CRBlockedState.h"
#import "CREndtrialState.h"
#import "CRFixGraceState.h"
#import "CRFixonState.h"
#import "CRIdleState.h"
#import "CRIntertrialState.h"
#import "CRFixateState.h"
#import "CRReactState.h"
#import "CRSaccadeState.h"
#import "CRStarttrialState.h"
#import "CRStimulate.h"
#import "CRStopState.h"
#import "CRTooFastState.h"
#import "CRDigitalOut.h"
#import "CRUtilities.h"

#define kFARate     10

long 				eotCode;			// End Of Trial code
BOOL 				fixated;
LLEyeWindow			*fixWindow;
LLEyeWindow			*respWindow;
CRStateSystem		*stateSystem;
TrialDesc			trial;
LLEyeWindow			*wrongWindow;

@implementation CRStateSystem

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

		[self addState:[[[CRBlockedState alloc] init] autorelease]];
		[self addState:[[[CREndtrialState alloc] init] autorelease]];
		[self addState:[[[CRFixonState alloc] init] autorelease]];
		[self addState:[[[CRFixGraceState alloc] init] autorelease]];
		[self addState:[[[CRIdleState alloc] init] autorelease]];
		[self addState:[[[CRIntertrialState alloc] init] autorelease]];
		[self addState:[[[CRStimulate alloc] init] autorelease]];
		[self addState:[[[CRFixateState alloc] init] autorelease]];
		[self addState:[[[CRTooFastState alloc] init] autorelease]];
		[self addState:[[[CRReactState alloc] init] autorelease]];
		[self addState:[[[CRSaccadeState alloc] init] autorelease]];
		[self addState:[[[CRStarttrialState alloc] init] autorelease]];
		[self addState:[[[CRStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"CRIdle"] andStopState:[self stateNamed:@"CRStop"]];

		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CRFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CRRespWindowWidthDegKey]];
		wrongWindow = [[LLEyeWindow alloc] init];
		[wrongWindow setWidthAndHeightDeg:[[task defaults] floatForKey:CRRespWindowWidthDegKey]];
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
	long index;
	
	attendLoc = rand() % 2;
	[CRUtilities updateBlockStatus];;
	blockStatus.blocksDone = blockStatus.sidesDone = blockStatus.instructDone = blockStatus.validPrimingDone = blockStatus.invalidPrimingDone = 0;
	for (index = 0; index < blockStatus.changes; index++) {
		blockStatus.validRepsDone[index] = blockStatus.invalidRepsDone[index] = 0;
	}
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
    LLGabor *gabor;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->orientationChangeDeg / [[task defaults] floatForKey:CRMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [[task synthDataDevice] setSpikeRateHz:[CRUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
 
    // Make a false alarm on some fraction of the trials
    
    if ((rand() % kFARate) == 0) {                  // FA
        if ((rand() % 3) == 0) {                    // to invalid side 1/3 of the time
            gabor = [stimuli gaborWithIndex:(1 - trial.attendLoc)];
        }
        else {                                      // to valid side 2/3 of the time
            gabor = [stimuli gaborWithIndex:trial.attendLoc];
        }
        [[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
    }
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:[CRUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries length:sizeof(long)];
}

@end
