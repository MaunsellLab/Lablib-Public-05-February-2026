//
//  ARFStateSystem.m
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFStateSystem.h"

#import "ARFBlockedState.h"
#import "ARFEndtrialState.h"
#import "ARFFixateState.h"
#import "ARFFixonState.h"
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

//- (void)dealloc;
//{
//    [fixWindow release];
//    [super dealloc];
//}

- (id)init {

    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[ARFBlockedState alloc] init]];
		[self addState:[[ARFEndtrialState alloc] init]];
		[self addState:[[ARFFixateState alloc] init]];
		[self addState:[[ARFFixonState alloc] init]];
		[self addState:[[ARFIdleState alloc] init]];
		[self addState:[[ARFIntertrialState alloc] init]];
		[self addState:[[ARFStartState alloc] init]];
        [self addState:[[ARFStarttrialState alloc] init]];
        [self addState:[[ARFStimulateState alloc] init]];
		[self addState:[[ARFStopState alloc] init]];
		[self setStartState:[self stateNamed:@"ARFStart"] andStopState:[self stateNamed:@"ARFStop"]];
        [controller setLogging:NO];

		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] 
			floatForKey:ARFFixWindowWidthDegKey]];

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

//	[endtrial performSelector:@selector(reset)];
    trialCounter = 0;
    
  
    
    [ARFUtilities updateBlockStatus];
    blockStatus.blocksDone = 0;
    blockStatus.repsRemaining = blockStatus.noResps;
    blockStatus.repsDone = 0;
    trialCounter = 0;
    
}

@end
