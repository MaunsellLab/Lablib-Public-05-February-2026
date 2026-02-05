//
//  MSPPStateSystem.m
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSPPStateSystem.h"
#import "UtilityFunctions.h"

#import "MSPPBlockedState.h"
#import "MSPPEndtrialState.h"
#import "MSPPFixGraceState.h"
#import "MSPPFixonState.h"
//#import "MSPPGapState.h"
#import "MSPPIdleState.h"
#import "MSPPIntertrialState.h"
///#import "MSPPPoststimState.h"
//#import "MSPPPrestimState.h"
#import "MSPPReactState.h"
#import "MSPPSaccadeState.h"
#import "MSPPStartState.h"
#import "MSPPStarttrialState.h"
//#import "MSPPIntervalOneState.h"
//#import "MSPPIntervalTwoState.h"
#import "MSPPStopState.h"
#import "MSPPStimulate.h"
#import "MSPPTargetsOnState.h"

long 					eotCode;			// End Of Trial code
BOOL 					fixated;
LLEyeWindow				*fixWindow;
BOOL					hadLeverDown;
BOOL					leverIsDown;
LLEyeWindow				*respWindows[kIntervals];
MSPPStateSystem			*stateSystem;
long					stimulusCorrects[kIntervals][kMaxLevels][kMaxLevels];
long					stimulusTotals[kIntervals][kMaxLevels][kMaxLevels];
TrialDesc				trial;

@implementation MSPPStateSystem

- (void)dealloc;
{
    [fixWindow release];
	[respWindows[kFirstInterval] release];
	[respWindows[kSecondInterval] release];
	[trialBlock release];
    [super dealloc];
}

- (id)init {

	long interval;
	
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

		[self addState:[[[MSPPBlockedState alloc] init] autorelease]];
		[self addState:[[[MSPPEndtrialState alloc] init] autorelease]];
		[self addState:[[[MSPPFixonState alloc] init] autorelease]];
		[self addState:[[[MSPPFixGraceState alloc] init] autorelease]];
//		[self addState:[[[MSPPGapState alloc] init] autorelease]];
		[self addState:[[[MSPPIdleState alloc] init] autorelease]];
		[self addState:[[[MSPPIntertrialState alloc] init] autorelease]];
//		[self addState:[[[MSPPIntervalOneState alloc] init] autorelease]];
//		[self addState:[[[MSPPIntervalTwoState alloc] init] autorelease]];
//		[self addState:[[[MSPPPoststimState alloc] init] autorelease]];
//		[self addState:[[[MSPPPrestimState alloc] init] autorelease]];
		[self addState:[[[MSPPReactState alloc] init] autorelease]];
		[self addState:[[[MSPPSaccadeState alloc] init] autorelease]];
		[self addState:[[[MSPPStartState alloc] init] autorelease]];
		[self addState:[[[MSPPStarttrialState alloc] init] autorelease]];
		[self addState:[[[MSPPStopState alloc] init] autorelease]];
		[self addState:[[[MSPPStimulate alloc] init] autorelease]];
		[self addState:[[[MSPPTargetsOnState alloc] init] autorelease]];
		[self setStartState:[self stateNamed:@"Start"] andStopState:[self stateNamed:@"Stop"]];
		[controller setLogging:NO];
		
		fixWindow = [[LLEyeWindow alloc] init];
		[fixWindow setWidthAndHeightDeg:[[task defaults] floatForKey:MSPPFixWindowWidthDegKey]];
		for (interval = kFirstInterval; interval < kIntervals; interval++) {
			respWindows[interval] = [[LLEyeWindow alloc] init];
			[respWindows[interval] setWidthAndHeightDeg:[[task defaults] 
						floatForKey:MSPPRespWindowWidthDegKey]];
		}

// Initialize the trialBlock that keeps track of trials and blocks

		trialBlock = [[LLTrialBlock alloc] 
				initWithTrialCount:[[task defaults] integerForKey:MSPP0ContrastsKey]
				triesCount:[[task defaults] integerForKey:MSPPTriesKey]
				blockCount:[[task defaults] integerForKey:MSPPBlockLimitKey]];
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

- (void) stop;												// stop the system
{
    [controller stop];
}

// Methods related to data events follow:

// Respond to a change in the number of blocks

- (void) blockLimit:(NSData *)eventData eventTime:(NSNumber *)eventTime {

	long limit;
	
	[eventData getBytes:&limit];
	[trialBlock setBlocks:limit];
}

- (void)contrastStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimParams stimParams[kMaxStim];
	
	if (stimType >= 0 && stimType == kVisualStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams[0].levels * stimParams[1].levels];
		[trialBlock reset];
	}
}

- (void) currentStimParams:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	StimParams stimParams[kMaxStim];
	
	if (stimType >= 0 && stimType == kElectricalStimulus) {
		[eventData getBytes:&stimParams];
        [trialBlock setTrialCount:stimParams[0].levels * stimParams[1].levels];
		[trialBlock reset];
	}
}

- (void)gap:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}

- (void)intervalOne:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long time;
	float normalizedValue, stimulusValue0, stimulusValue1;

	long intervalMS = [[task defaults] integerForKey:MSPPIntervalMSKey];
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	stimulusValue0 = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue0 : 0;
	stimulusValue1 = (trial.stimulusInterval == kFirstInterval) ? trial.stimulusValue1 : 0;
	normalizedValue = MAX(stimulusValue0, stimulusValue1) /[[task defaults] floatForKey:MSPP0MaxContrastKey];
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
		for (time = 0; time < 4; time ++) {
			if (intervalMS <= 150 + 100 * time) {
				[sounds[time] play];
				break;
			}
		}
		if (time > 3) {
			[sounds[time] play];
		}
	}
}

- (void)intervalTwo:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	long time;
	float normalizedValue, stimulusValue0, stimulusValue1;
	
	long intervalMS = [[task defaults] integerForKey:MSPPIntervalMSKey];
	NSSound *sounds[] = {sound200Hz100msSq, sound200Hz200msSq, sound200Hz300msSq, sound200Hz400msSq, sound200Hz500msSq};
	
	stimulusValue0 = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue0 : 0;
	stimulusValue1 = (trial.stimulusInterval == kSecondInterval) ? trial.stimulusValue1 : 0;
	normalizedValue = MAX(stimulusValue0, stimulusValue1) /[[task defaults] floatForKey:MSPP0MaxContrastKey];
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(normalizedValue) atTime:[LLSystemUtil getTimeS]];
	if ([[task defaults] boolForKey:MSPPDoSoundsKey]) {
		for (time = 0; time < 4; time ++) {
			if (intervalMS <= 150 + 100 * time) {
				[sounds[time] play];
				break;
			}
		}
		if (time > 3) {
			[sounds[time] play];
		}
	}
}

- (void)postStimuli:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
	[[task synthDataDevice] setSpikeRateHz:spikeRateFromStimValue(0.0) atTime:[LLSystemUtil getTimeS]];
}


// When the stimulus type changes, we need to change the number of trials per block
// and reset the counters.

- (void) stimulusType:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long newStimType;
	StimParams *pStimParams;
	
	[eventData getBytes:&newStimType];
    if (stimType != newStimType) {
        stimType = newStimType;
		pStimParams = getStimParams(stimType);
        [trialBlock setTrialCount:pStimParams[0].levels * pStimParams[1].levels];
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
