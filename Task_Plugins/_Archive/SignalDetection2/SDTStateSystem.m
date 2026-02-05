//
//  SDTStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDTStateSystem.h"
#import "SDTBlockedState.h"
#import "SDTEndtrialState.h"
#import "SDTFixGraceState.h"
#import "SDTFixonState.h"
#import "SDTIdleState.h"
#import "SDTIntertrialState.h"
#import "SDTFixateState.h"
#import "SDTPostSampleState.h"
#import "SDTPostTestState.h"
#import "SDTReactState.h"
#import "SDTSaccadeState.h"
#import "SDTStarttrialState.h"
#import "SDTSampleState.h"
#import "SDTStopState.h"
#import "SDTTest1State.h"
#import "SDTTest2State.h"
#import "SDTTooFastState.h"
#import "SDTDigitalOut.h"
#import "SDTUtilities.h"

#define kFARate     10

long            currentStimType;
long            eotCode;			// End Of Trial code
long            numBonus;           // number of bonus rewards
long            bonusTimerCount;
BOOL            tooFastBool;        // used for the bonus reward feature (2013-12-02)
BOOL 			fixated;
LLEyeWindow		*fixWindow;
LLEyeWindow		*respWindow;
SDTStateSystem	*stateSystem;
TrialDesc		trial;

@implementation SDTStateSystem

- (void)dealloc {

    [fixWindow release];
	[respWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[SDTBlockedState alloc] init] autorelease]];
		[self addState:[[[SDTEndtrialState alloc] init] autorelease]];
		[self addState:[[[SDTFixonState alloc] init] autorelease]];
		[self addState:[[[SDTFixGraceState alloc] init] autorelease]];
		[self addState:[[[SDTIdleState alloc] init] autorelease]];
		[self addState:[[[SDTIntertrialState alloc] init] autorelease]];
		[self addState:[[[SDTFixateState alloc] init] autorelease]];
		[self addState:[[[SDTPostSampleState alloc] init] autorelease]];
		[self addState:[[[SDTPostTestState alloc] init] autorelease]];
		[self addState:[[[SDTReactState alloc] init] autorelease]];
		[self addState:[[[SDTSaccadeState alloc] init] autorelease]];
		[self addState:[[[SDTSampleState alloc] init] autorelease]];
		[self addState:[[[SDTStarttrialState alloc] init] autorelease]];
		[self addState:[[[SDTStopState alloc] init] autorelease]];
		[self addState:[[[SDTTest1State alloc] init] autorelease]];
		[self addState:[[[SDTTest2State alloc] init] autorelease]];
		[self addState:[[[SDTTooFastState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"SDTIdle"] andStopState:[self stateNamed:@"SDTStop"]];
        
        //attendLoc = rand() % 2; // Thomas 2014 Feb 24
        attendLoc = 1; // Temporary change to start left as valid (attend) location
        
		[controller setLogging:YES];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDTFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDTRespWindowWidthDegKey]];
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
	long sIndex, tIndex;
	

    //attendLoc = rand() %2;
    attendLoc = 1 - attendLoc; // Thomas 2014-01-24: instead of "rand() %2"
    
	[SDTUtilities updateBlockStatus];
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
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
    LLGabor *gabor;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->directionDeg[0] / [[task defaults] floatForKey:SDTMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [[task synthDataDevice] setSpikeRateHz:[SDTUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
 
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
    [[task synthDataDevice] setSpikeRateHz:[SDTUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries length:sizeof(long)];
}

@end
