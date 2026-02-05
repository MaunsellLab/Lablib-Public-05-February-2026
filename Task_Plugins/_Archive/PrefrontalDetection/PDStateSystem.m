//
//  PDStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PDStateSystem.h"
#import "PDBlockedState.h"
#import "PDEndtrialState.h"
#import "PDFixGraceState.h"
#import "PDFixonState.h"
#import "PDIdleState.h"
#import "PDIntertrialState.h"
#import "PDFixateState.h"
#import "PDGoalonState.h"
#import "PDPostSampleState.h"
#import "PDPostTestState.h"
#import "PDReactState.h"
#import "PDSaccadeState.h"
#import "PDStarttrialState.h"
#import "PDSampleState.h"
#import "PDStopState.h"
#import "PDTest1State.h"
#import "PDTest2State.h"
#import "PDTooFastState.h"
#import "PDDigitalOut.h"
#import "PDUtilities.h"

#define kFARate     10

long            currentStimType;
long            eotCode;			// End Of Trial code
long            numBonus;           // number of bonus rewards
long            bonusTimerCount;
long            incompleteCode;
BOOL 			fixated;
LLEyeWindow		*fixWindow;
LLEyeWindow		*respWindow;
PDStateSystem	*stateSystem;
TrialDesc		trial;
BOOL            isSaccadeEarly;
BOOL            isSaccadeTooFast;
BOOL            isSaccadeWrong;
BOOL            redoError;
BOOL            redoIncomplete;

@implementation PDStateSystem

- (void)dealloc {

    [fixWindow release];
	[respWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[PDBlockedState alloc] init] autorelease]];
		[self addState:[[[PDEndtrialState alloc] init] autorelease]];
		[self addState:[[[PDFixonState alloc] init] autorelease]];
		[self addState:[[[PDFixGraceState alloc] init] autorelease]];
        [self addState:[[[PDGoalonState alloc] init] autorelease]];
		[self addState:[[[PDIdleState alloc] init] autorelease]];
		[self addState:[[[PDIntertrialState alloc] init] autorelease]];
		[self addState:[[[PDFixateState alloc] init] autorelease]];
		[self addState:[[[PDPostSampleState alloc] init] autorelease]];
		[self addState:[[[PDPostTestState alloc] init] autorelease]];
		[self addState:[[[PDReactState alloc] init] autorelease]];
		[self addState:[[[PDSaccadeState alloc] init] autorelease]];
		[self addState:[[[PDSampleState alloc] init] autorelease]];
		[self addState:[[[PDStarttrialState alloc] init] autorelease]];
		[self addState:[[[PDStopState alloc] init] autorelease]];
		[self addState:[[[PDTest1State alloc] init] autorelease]];
		[self addState:[[[PDTest2State alloc] init] autorelease]];
		[self addState:[[[PDTooFastState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"PDIdle"] andStopState:[self stateNamed:@"PDStop"]];
        
        attendLoc = rand() % 2; // Thomas 2014 Feb 24
        
        redoError = NO;
        redoIncomplete = NO;

		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:PDFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:PDRespWindowWidthDegKey]];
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

- (void) reset:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
	long sIndex, tIndex;
	
    attendLoc = 1 - attendLoc; // Thomas 2014-01-24: instead of "rand() %2"
	[PDUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.sidesDone = blockStatus.validInstructDone = blockStatus.invalidInstructDone = blockStatus.validDecoyDone = blockStatus.invalidDecoyDone = 0;
	for (sIndex = 0; sIndex < blockStatus.numOri; sIndex++) {
        for (tIndex = 0; tIndex < blockStatus.numOri; tIndex++) {
            blockStatus.validRepsRemaining[sIndex][tIndex] = blockStatus.validReps;
            if ((sIndex == tIndex) && blockStatus.numOri > 1) {
                blockStatus.validRepsRemaining[sIndex][tIndex] *= blockStatus.numOri - 1;
            }
        }
	}
    // invalids (only one orientation difference, two different orientations); note to self: matrix indices start at 0
    for (sIndex = 0; sIndex < 2; sIndex++) {
        for (tIndex = 0; tIndex < 2; tIndex++) {
            blockStatus.invalidRepsRemaining[sIndex][tIndex] = blockStatus.invalidReps;
        }
    }
    blockStatus.repsPerSide = 2 * blockStatus.validReps * blockStatus.numOri * (blockStatus.numOri - 1) + 4 * blockStatus.invalidReps;
        // "4" for invalid because there are always only 2 orientations for invalid, and 2*n*(n-1) with n = 2 gives 4
    trialCounter = 0;
    redoError = NO;
    redoIncomplete = NO;
}

- (void) stimulus:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
    LLGabor *gabor;
	StimDesc *pPD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pPD->directionDeg[0] / [[task defaults] floatForKey:PDMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [[task synthDataDevice] setSpikeRateHz:[PDUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
 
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

- (void) stimulusOff:(NPData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:[PDUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NPData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries length:sizeof(long)];
}

@end
