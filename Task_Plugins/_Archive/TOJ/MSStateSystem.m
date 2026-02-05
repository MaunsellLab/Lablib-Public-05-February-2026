//
//  MSStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSStateSystem.h"
#import "UtilityFunctions.h"

#import "MSBlockedState.h"
#import "MSEndtrialState.h"
#import "MSFixGraceState.h"
#import "MSFixonState.h"
#import "MSGapState.h"
#import "MSIdleState.h"
#import "MSIntertrialState.h"
#import "MSLeverRelWindowState.h"  
#import "MSLeverResp1State.h"   
#import "MSLeverResp2State.h"   
#import "MSPoststimState.h"
#import "MSPrestimState.h"
#import "MSReactState.h"
#import "MSSaccadeState.h"
#import "MSStartState.h"
#import "MSStarttrialState.h"
#import "MSIntervalOneState.h"
#import "MSIntervalTwoState.h"
#import "MSStopState.h"
#import "MSTargetsOnState.h"

#import "MSFixateState.h"
#import "MSLeverTouchState.h"
#import "MSAfterLeverResp1State.h"

#import "MSLeverBeepState.h"


#import "MSPostCorrectState.h"
#import "MSPostRewardState.h"






long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
BOOL                    leverisDownFlag;
BOOL					touchingLever;
BOOL					removeCondition;
BOOL                    eraseFP; // used for training, sma added 071511
BOOL                    ignoresLever;
LLEyeWindow				*respWindows[kIntervals];
MSStateSystem			*stateSystem;
TrialDesc				trial;


@implementation MSStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindows[kFirst] release];
	[respWindows[kSecond] release];
	[trialBlock release];
    [super dealloc];
}

- (id)init {

	long interval;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MSBlockedState alloc] init] autorelease]];
		[self addState:[[[MSEndtrialState alloc] init] autorelease]];
		[self addState:[[[MSFixonState alloc] init] autorelease]];
		[self addState:[[[MSFixGraceState alloc] init] autorelease]];
//		[self addState:[[[MSGapState alloc] init] autorelease]];
		[self addState:[[[MSIdleState alloc] init] autorelease]];
		[self addState:[[[MSIntertrialState alloc] init] autorelease]];
		[self addState:[[[MSIntervalOneState alloc] init] autorelease]];
		[self addState:[[[MSIntervalTwoState alloc] init] autorelease]];
		[self addState:[[[MSPoststimState alloc] init] autorelease]];
		[self addState:[[[MSPrestimState alloc] init] autorelease]];
		[self addState:[[[MSReactState alloc] init] autorelease]];
		[self addState:[[[MSSaccadeState alloc] init] autorelease]];
		[self addState:[[[MSStartState alloc] init] autorelease]];
		[self addState:[[[MSStarttrialState alloc] init] autorelease]];
		[self addState:[[[MSStopState alloc] init] autorelease]];
		[self addState:[[[MSTargetsOnState alloc] init] autorelease]];
		
		[self addState:[[[MSLeverRelWindowState alloc] init] autorelease]];//sma added
		[self addState:[[[MSLeverResp1State alloc] init] autorelease]];//sma added
		[self addState:[[[MSLeverResp2State alloc] init] autorelease]];//sma added
		
		[self addState:[[[MSPostCorrectState alloc] init] autorelease]];//sma added
		[self addState:[[[MSPostRewardState alloc] init] autorelease]];//sma added

		
		
		[self addState:[[[MSLeverTouchState alloc] init] autorelease]];//sma added
		[self addState:[[[MSFixateState alloc] init] autorelease]];//sma added
		[self addState:[[[MSAfterLeverResp1State alloc] init] autorelease]];//sma added
		
		[self addState:[[[MSLeverBeepState alloc] init] autorelease]];//sma added

		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:YES];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSFixWindowWidthDegKey]];
		for (interval = kFirst; interval < kIntervals; interval++) {
			respWindows[interval] = [[LLEyeWindow alloc] init];
			[respWindows[interval] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MSRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		trialBlock = [[LLTrialBlock alloc] 
				initWithTrialCount:[[task defaults] integerForKey:MSContrastsKey]
				triesCount:1
//				triesCount:[[task defaults] integerForKey:MSTriesKey]
				blockCount:[[task defaults] integerForKey:MSBlockLimitKey]];
		stimType = -1;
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

// Respond to a change in the number of blocks

- (void) blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long limit;
	
	[eventData getBytes:&limit];
	[trialBlock setBlocks:limit];
}

- (void) contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kVisualStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams.levels];
		[trialBlock reset];
	}
}

- (void) currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	if (stimType >= 0 && stimType == kElectricalStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams.levels];
		[trialBlock reset];
	}
}


- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[trialBlock reset];
	
// The indirect way of calling reset in the end trial state is used to avoid a circularity
// in header files refrences.

	[[[task stateSystem] stateNamed:@"Endtrial"] performSelector:@selector(reset)];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries];
	[trialBlock setTriesCount:tries];
}

@end
