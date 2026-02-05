//
//  SRFMStateSystem.m
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "SRFMStateSystem.h"

#import "SRFMBlockedState.h"
#import "SRFMEndtrialState.h"
#import "SRFMPreStimState.h"
#import "SRFMStimState.h"
#import "SRFMInterStimState.h"
#import "SRFMFixonState.h"
#import "SRFMIdleState.h"
#import "SRFMIntertrialState.h"
#import "SRFMStartState.h"
#import "SRFMStarttrialState.h"
#import "SRFMStopState.h" 

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
SRFMStateSystem			*stateSystem;

@implementation SRFMStateSystem

- (void)dealloc {
    
	[stimlistcontrol release];
	
    [fixWindow release];
    [super dealloc];
}

- (id)init {

    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[SRFMBlockedState alloc] init] autorelease]];
		[self addState:[[[SRFMEndtrialState alloc] init] autorelease]];
		[self addState:[[[SRFMPreStimState alloc] init] autorelease]];
		[self addState:[[[SRFMFixonState alloc] init] autorelease]];
		[self addState:[[[SRFMStimState alloc] init] autorelease]];
		[self addState:[[[SRFMInterStimState alloc] init] autorelease]];
		[self addState:[[[SRFMIdleState alloc] init] autorelease]];
		[self addState:[[[SRFMIntertrialState alloc] init] autorelease]];
		[self addState:[[[SRFMStartState alloc] init] autorelease]];
		[self addState:[[[SRFMStarttrialState alloc] init] autorelease]];
		[self addState:[[[SRFMStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"SRFMIdle"] andStopState:[self stateNamed:@"SRFMStop"]];
		[self->controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] 
			floatForKey:SRFMFixWindowWidthDegKey]];

// Initialize the trialBlock that keeps track of trials and blocks

		stimlistcontrol = [[SRFMStimListController alloc] init];
        stateSystem = self;
		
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
		
	[stimlistcontrol initVar];
}

@end
