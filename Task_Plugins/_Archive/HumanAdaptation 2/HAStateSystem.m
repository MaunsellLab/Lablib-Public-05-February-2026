//
//  HAStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "HAStateSystem.h"
#import "UtilityFunctions.h"

#import "HABlockedState.h"
#import "HAEndtrialState.h"
#import "HAFixGraceState.h"
#import "HAFixonState.h"
#import "HAIdleState.h"
#import "HAIntertrialState.h"
#import "HALeverState.h"
#import "HAPosttargetState.h"
#import "HAPrestimState.h"
#import "HAReactState.h"
#import "HAStartState.h"
#import "HAStarttrialState.h"
#import "HAIntervalOneState.h"
#import "HAStopState.h"

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
HAStateSystem			*stateSystem;
TrialDesc				trial;
//Stimulation				currentStimParams;

@implementation HAStateSystem

- (void)dealloc {

	[fixWindow release];
	[trialBlock release];
	//[controller release];
    [super dealloc];
}

- (id)init {

    long blockImages;
	
	if ((self = [super init]) != nil) {

// create & initialize the state system's states
		
		[self addState:[[[HABlockedState alloc] init] autorelease]];
		[self addState:[[[HAEndtrialState alloc] init] autorelease]];
		[self addState:[[[HAFixonState alloc] init] autorelease]];
		[self addState:[[[HAFixGraceState alloc] init] autorelease]];
		[self addState:[[[HAIdleState alloc] init] autorelease]];
		[self addState:[[[HAIntertrialState alloc] init] autorelease]];
        [self addState:[[[HAIntervalOneState alloc] init] autorelease]];
		[self addState:[[[HALeverState alloc] init] autorelease]];
		[self addState:[[[HAPosttargetState alloc] init] autorelease]];
		[self addState:[[[HAPrestimState alloc] init] autorelease]];
		[self addState:[[[HAReactState alloc] init] autorelease]];
		[self addState:[[[HAStartState alloc] init] autorelease]];
		[self addState:[[[HAStarttrialState alloc] init] autorelease]];
		[self addState:[[[HAStopState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:HAFixWindowWidthDegKey]];
		
// Initialize the trialBlock that keeps track of trials and blocks
		blockImages = ([[task defaults] integerForKey:HATestImagesKey] + 1) * [[task defaults] integerForKey:HATestImagesKey];
		trialBlock = [[LLTrialBlock alloc] 
				initWithTrialCount:blockImages //[[task defaults] integerForKey:HAImageStimsKey]
				triesCount:[[task defaults] integerForKey:HATriesKey]
				blockCount:[[task defaults] integerForKey:HABlockLimitKey]];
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
	// NSLog(@"trialBlock limit %d", limit);
}

// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long newStimType;
	StimParams *pStimParams;
	
	[eventData getBytes:&newStimType];
    if (stimType != newStimType) {
        stimType = newStimType;
		pStimParams = getStimParams();
        [trialBlock setTrialCount:pStimParams->levels];
		[trialBlock reset];
	}

}

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	[trialBlock reset];
	[stimuli resetImageDoneTable];
//	[stimuli resetTargetDoneTable];
/*	
	[stimuli removeImages];
	if ([[task defaults] integerForKey:HAStimTypeKey] == kSelectStimulus) {
		[[task defaults] setInteger:0 forKey:HAImageStimsLoadedKey];
		[[task defaults] setInteger:0 forKey:HAImageTargetsLoadedKey];

	} else {
		[[task defaults] setInteger:0 forKey:HAInvarStimsLoadedKey];
		[[task defaults] setInteger:0 forKey:HAInvarTargetsLoadedKey];

	}
*/	
// The indirect way of calling reset in the end trial state is used to avoid a circularity
// in header files refrences.

	[[[task stateSystem] stateNamed:@"Endtrial"] performSelector:@selector(reset)];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long tries;
	
	[eventData getBytes:&tries];
	//[trialBlock setTriesCount:tries];
}

// To add the new event

- (void) imageStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	StimParams stimParams;
	
	[eventData getBytes:&stimParams];
    [trialBlock setTrialCount:stimParams.levels];
	[trialBlock reset];
}

/*
- (void) stimulusOn:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long startTime;
	
	startTime = [eventTime longValue];
	currentStimParams = [stimuli getStimParams];
	currentStimParams.startTime = startTime;
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long endTime;
	
	endTime = [eventTime longValue];
	currentStimParams.endTime = endTime;
	[[task dataDoc] putEvent:@"stim" withData:&currentStimParams];
}
*/
@end
