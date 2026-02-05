//
// ARFStateSystem.m
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARFStateSystem.h"

#import "ARFBlockedState.h"
#import "ARFEndtrialState.h"
#import "ARFFixateState.h"
#import "ARFFixonState.h"
#import "ARFFixoffState.h"
#import "ARFIdleState.h"
#import "ARFIntertrialState.h"
#import "ARFStartState.h"
#import "ARFStarttrialState.h"
#import "ARFStimulateState.h"
#import "ARFStopState.h"
#import "ARFDigitalOut.h"
#import "ARFUtilities.h"

#define kFARate     10

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
ARFStateSystem			*stateSystem;
TrialDesc				trial;

@implementation ARFStateSystem

- (void)dealloc;
{
    [fixWindow release];
    [super dealloc];
}

- (id)init {

    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[ARFBlockedState alloc] init] autorelease]];
		[self addState:[[[ARFEndtrialState alloc] init] autorelease]];
		[self addState:[[[ARFFixateState alloc] init] autorelease]];
        [self addState:[[[ARFFixonState alloc] init] autorelease]];
        [self addState:[[[ARFFixoffState alloc] init] autorelease]];
		[self addState:[[[ARFIdleState alloc] init] autorelease]];
		[self addState:[[[ARFIntertrialState alloc] init] autorelease]];
		[self addState:[[[ARFStartState alloc] init] autorelease]];
        [self addState:[[[ARFStarttrialState alloc] init] autorelease]];
        [self addState:[[[ARFStimulateState alloc] init] autorelease]];
		[self addState:[[[ARFStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"ARFStart"] andStopState:[self stateNamed:@"ARFStop"]];
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] 
			floatForKey:ARFFixWindowWidthDegKey] / 2.0];

// Initialize the trialBlock that keeps track of trials and blocks

    }
    return self;
}

- (BOOL) running {

    return [controller running];
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS {			// start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop {										// stop the system

    [controller stop];
}

// Methods related to data events follow:

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    // The indirect way of calling reset in the end trial state is used to avoid a circularity
    // in header files refrences.
    [ARFUtilities updateBlockStatus];
    blockStatus.blocksDone = 0;
    blockStatus.toneRepsRemaining = blockStatus.noReps;
    blockStatus.laserRepsRemaining = blockStatus.noLaserReps;
    blockStatus.toneLaserRepsRemaining = blockStatus.noToneLaserReps;
    blockStatus.repsDone = 0;
    trialCounter = 0;
    
}

@end
