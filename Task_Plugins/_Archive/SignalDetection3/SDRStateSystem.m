//
//  SDRStateSystem.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDRStateSystem.h"
#import "SDRBlockedState.h"
#import "SDREndtrialState.h"
#import "SDRFixGraceState.h"
#import "SDRFixonState.h"
#import "SDRIdleState.h"
#import "SDRIntertrialState.h"
#import "SDRFixateState.h"
#import "SDRPostSampleState.h"
#import "SDRPostTestState.h"
#import "SDRReactState.h"
#import "SDRSaccadeState.h"
#import "SDRStarttrialState.h"
#import "SDRSampleState.h"
#import "SDRStopState.h"
#import "SDRTest1State.h"
#import "SDRTest2State.h"
#import "SDRTooFastState.h"
#import "SDRDigitalOut.h"
#import "SDRUtilities.h"

#define kFARate     10

long            currentStimType;
long            eotCode;			// End Of Trial code
long            numBonus;           // number of bonus rewards
long            bonusTimerCount;
BOOL            tooFastBool;        // used for the bonus reward feature (2013-12-02)
BOOL 			fixated;
LLEyeWindow		*fixWindow;
LLEyeWindow		*respWindow;
SDRStateSystem	*stateSystem;
TrialDesc		trial;

@implementation SDRStateSystem

- (void)dealloc {

    [fixWindow release];
	[respWindow release];
    [super dealloc];
}

- (id)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[SDRBlockedState alloc] init] autorelease]];
		[self addState:[[[SDREndtrialState alloc] init] autorelease]];
		[self addState:[[[SDRFixonState alloc] init] autorelease]];
		[self addState:[[[SDRFixGraceState alloc] init] autorelease]];
		[self addState:[[[SDRIdleState alloc] init] autorelease]];
		[self addState:[[[SDRIntertrialState alloc] init] autorelease]];
		[self addState:[[[SDRFixateState alloc] init] autorelease]];
		[self addState:[[[SDRPostSampleState alloc] init] autorelease]];
		[self addState:[[[SDRPostTestState alloc] init] autorelease]];
		[self addState:[[[SDRReactState alloc] init] autorelease]];
		[self addState:[[[SDRSaccadeState alloc] init] autorelease]];
		[self addState:[[[SDRSampleState alloc] init] autorelease]];
		[self addState:[[[SDRStarttrialState alloc] init] autorelease]];
		[self addState:[[[SDRStopState alloc] init] autorelease]];
		[self addState:[[[SDRTest1State alloc] init] autorelease]];
		[self addState:[[[SDRTest2State alloc] init] autorelease]];
		[self addState:[[[SDRTooFastState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"SDRIdle"] andStopState:[self stateNamed:@"SDRStop"]];
        
        //attendLoc = rand() % 2; // Thomas 2014 Feb 24
        attendLoc = 1; // Temporary change to start left as valid (attend) location
        
		[controller setLogging:NO];
	
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDRFixWindowWidthDegKey]];
			
		respWindow = [[LLEyeWindow alloc] init];
		[respWindow setWidthAndHeightDeg:[[task defaults] floatForKey:SDRRespWindowWidthDegKey]];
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
	long sIndex;
    
    // **Temporary
    //if ([[task defaults] boolForKey:SDRDoSideKey]) {
       attendLoc = 1 - attendLoc;
    //}
    
	[SDRUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.sidesDone = 0;
    blockStatus.validInstructDone = blockStatus.invalidInstructDone = 0;
    blockStatus.validDecoyDone = blockStatus.invalidDecoyDone = 0;
	for (sIndex = 0; sIndex < blockStatus.numOri; sIndex++) {
        blockStatus.validRepsRemaining[0][sIndex] = blockStatus.validReps[sIndex];
        blockStatus.validRepsRemaining[1][sIndex] = blockStatus.validReps[sIndex];
        blockStatus.invalidRepsRemaining[0][sIndex] = blockStatus.invalidReps[sIndex];
        blockStatus.invalidRepsRemaining[1][sIndex] = blockStatus.invalidReps[sIndex];
    }
    
    // Reps match * 2 for base orientations * 2 for non-matches
    
    blockStatus.repsPerSide = 4 * (blockStatus.validReps[0] + blockStatus.invalidReps[0]);
    trialCounter = 0;
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	float normalizedValue, baselineValue;
    LLGabor *gabor;
	StimDesc *pSD = (StimDesc *)[eventData bytes];
	
	baselineValue = 0.1;
	normalizedValue = pSD->directionDeg[0] / [[task defaults] floatForKey:SDRMaxDirChangeDegKey];
	normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [[task synthDataDevice] setSpikeRateHz:[SDRUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
 
    // Make a false alarm on some fraction of the trials
    
    if ((rand() % kFARate) == 0) {                  // FA
        if ((rand() % 3) == 0) {                    // to invalid side 1/3 of the time
            gabor = [stimuli gaborWithIndex:(1 - trial.attendLoc)];
        }
        else {                                      // to valid side 2/3 of the time
            gabor = [stimuli gaborWithIndex:trial.attendLoc];
        }
//        [[task synthDataDevice] setEyeTargetOn:NSMakePoint([gabor azimuthDeg], [gabor elevationDeg])];
    }
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [[task synthDataDevice] setSpikeRateHz:[SDRUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries length:sizeof(long)];
}

@end
