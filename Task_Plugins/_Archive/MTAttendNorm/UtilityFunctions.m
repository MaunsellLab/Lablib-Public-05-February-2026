//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTAN.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.0225
#define kDrivenRate			100.0
#define kSpontRate			15.0

void announceEvents(void) {

    long lValue;
    long floatValue;
	char *idString = "MTAttendNorm Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];
    floatValue = [[task defaults] floatForKey:MTANEccentricityDegKey];
	[[task dataDoc] putEvent:@"eccentricityDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTANPolarAngleDegKey];
	[[task dataDoc] putEvent:@"polarAngleDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTANSeparationDegKey];
	[[task dataDoc] putEvent:@"separationDeg" withData:(Ptr)&floatValue];

    lValue = [[task defaults] integerForKey:MTANStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANInterstimMSKey];
	[[task dataDoc] putEvent:@"interstimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANInterstimMSKey];
	[[task dataDoc] putEvent:@"stimLeadMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANStimLeadMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MTANStimRepsPerBlockKey];
	[[task dataDoc] putEvent:@"stimRepsPerBlock" withData:(void *)&lValue];
}

 NSPoint azimuthAndElevationForStimIndex(long index)
 {
	float polarAngleDeg, eccentricityDeg, separationDeg;
	NSPoint aziEle;

	eccentricityDeg = [[task defaults] floatForKey:MTANEccentricityDegKey];
	separationDeg = [[task defaults] floatForKey:MTANSeparationDegKey];
	 polarAngleDeg = [[task defaults] floatForKey:MTANPolarAngleDegKey]; 
	 switch (index) {
		 case kPreferredGabor:
			 polarAngleDeg += separationDeg / 2.0;
			 break;
		 case kNullGabor:
			 polarAngleDeg -= separationDeg / 2.0;
			 break;
		 case kOutsideGabor:
			 polarAngleDeg += 180.0;
			 break;
	 }
	aziEle.x = eccentricityDeg * cos(polarAngleDeg / kDegPerRadian);
	aziEle.y = eccentricityDeg * sin(polarAngleDeg / kDegPerRadian);
	return aziEle;
}

extern float contrastFromIndex(long index, long state)
{
	return(valueFromIndex(index, getStimParams(), state));
}

long getContrastsPerState(long state) 
{
	return (state < kAttOutPreferred) ? 2 : [[task defaults] integerForKey:MTANContrastsKey];
}
	
StimParams *getStimParams(void)
{
	static StimParams params;
	
	params.levels = [[task defaults] integerForKey:MTANContrastsKey];
	params.maxValue = [[task defaults] floatForKey:MTANMaxContrastKey];
	params.factor = [[task defaults] floatForKey:MTANContrastFactorKey];
	return &params;
}

void putBlockDataEvents(long blocksDone)
{
	long value;

	value = stimDoneThisBlock(blocksDone);
	[[task dataDoc] putEvent:@"blockStimDone" withData:(void *)&value];
	[[task dataDoc] putEvent:@"blocksDone" withData:(void *)&blocksDone];
}

long repsDoneForState(long state) {

	long c0, c1, done, contrasts;
	
	contrasts = [[task defaults] integerForKey:MTANContrastsKey];
	for (c0 = 0, done = LONG_MAX; c0 < contrasts; c0++) {
		for (c1 = 0; c1 < contrasts; c1++) {
			done = MIN(done, stimDone[state][c0][c1]);
		}
	}
	return done;
}

void requestReset(void) {

    if ([task mode] == kTaskIdle) {
        reset();
    }
    else {
        resetFlag = YES;
    }
}

void reset(void) {

    long resetType = 0;
    
	[[task dataDoc] putEvent:@"reset" withData:&resetType];
}

float spikeRateFromStimValue(float normalizedValue) {

	double vSquared;
	
	vSquared = normalizedValue * normalizedValue;
	return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

// Return the number of stimulus repetitions in a block (kNumStim * repsPerBlock * contrasts)  

long stimPerBlock(void) {

	return kNumStim * [[task defaults] integerForKey:MTANStimRepsPerBlockKey] * 
									[[task defaults] integerForKey:MTANContrastsKey];
}

// Return the number of stimuli completed in the current block  

long stimDoneThisBlock(long blocksDone) {

	long state, c0, c1, contrasts, reps, done[kAttendStates], totalDone;
	
	contrasts = [[task defaults] integerForKey:MTANContrastsKey];
	reps = [[task defaults] integerForKey:MTANStimRepsPerBlockKey];
	for (state = totalDone = 0; state < kAttendStates; state++) {
		for (c0 = 0, done[state] = LONG_MAX; c0 < contrasts; c0++) {
			for (c1 = 0; c1 < contrasts; c1++) {
				done[state] = MIN(done[state], stimDone[state][c0][c1]);
			}
		}
		done[state] = MIN(done[state] - blocksDone * reps, (blocksDone + 1) * reps);
		totalDone += done[state];
	}
	return (totalDone);
}

void updateBlockStatus(void) {

	long c0, c1, state;

	blockStatus.statesPerBlock = kAttendStates;
	blockStatus.blockLimit = [[task defaults] integerForKey:MTANBlockLimitKey];
	for (state = 0; state < kAttendStates; state++) {
		blockStatus.contrastsPerState[state] = getContrastsPerState(state);
		blockStatus.presPerState[state] = blockStatus.contrastsPerState[state] * blockStatus.contrastsPerState[state]
									* [[task defaults] integerForKey:MTANStimRepsPerBlockKey];
	}
	blockStatus.presDoneThisState = -(blockStatus.blocksDone * blockStatus.presPerState[blockStatus.attendState]);
	for (c0 = 0; c0 < blockStatus.contrastsPerState[blockStatus.attendState]; c0++) {
		for (c1 = 0; c1 < blockStatus.contrastsPerState[blockStatus.attendState]; c1++) {
			blockStatus.presDoneThisState += stimDone[blockStatus.attendState][c0][c1];
		}
	}
	
// If we've finished the presentations for this state, we need to pick a new state
	
	if (blockStatus.presDoneThisState >= blockStatus.presPerState[blockStatus.attendState]) {
		blockStatus.doneStates[blockStatus.attendState]++;
		
// If we've finished all states for this block, then we need to advance to the next block and 
// pick a random state
		
		if (++blockStatus.statesDoneThisBlock >= blockStatus.statesPerBlock) {
			blockStatus.blocksDone++;
			for (state = 0; state < kAttendStates; state++) {
				blockStatus.doneStates[state] = 0;
			}
			blockStatus.statesDoneThisBlock = 0;
			blockStatus.attendState = rand() % kAttendStates;
		}
		else {
			if (blockStatus.attendLoc < kAttOutPreferred) {				// from RF, can do anything
				while (blockStatus.doneStates[blockStatus.attendState] > 0) {
					blockStatus.attendState = rand() % kAttendStates;
				}
			}
			else {														// outside RF
				if (blockStatus.doneStates[kAttOutPreferred] + blockStatus.doneStates[kAttOutNull] + 
													blockStatus.doneStates[kAttOutInter] < 3) {
					while (blockStatus.doneStates[blockStatus.attendState] > 0) {	// do remaining outside RF
						blockStatus.attendState = (rand() % 3) + kAttOutPreferred;
					}
				}
				else {													// done with outside states
					while (blockStatus.doneStates[blockStatus.attendState] > 0) {	// pick an inside RF state
						blockStatus.attendState = rand() % 2;
					}
				}
			}
		}
		blockStatus.attendLoc = MIN(blockStatus.attendState, 2);	// attendState 2-4 are loc 2
		blockStatus.instructsDone = 0; 
		blockStatus.presDoneThisState = 0;
	}
}
	
float valueFromIndex(long index, StimParams *pStimParams, long state)
{
	short c, contrasts;
	float contrast, level, contrastFactor;

// For kAttPreferred and kAttNull states, contrast is either 0 or max
	
	if (state < kAttOutPreferred) {
		contrast = (index == 0) ? 0.0 : pStimParams->maxValue;
	}

// For kAttOut* states, compute the contrast
	
	else {
		contrasts = pStimParams->levels;
		contrastFactor = pStimParams->factor;
		switch (contrasts) {
		case 1:								// Just the 100% stimulus
			contrast = pStimParams->maxValue;
			break;
		case 2:								// Just 100% and 0% contrast stimuli
			contrast = (index == 0) ? 0 : pStimParams->maxValue;
			break;
		default:							// Other contrasts as well
			if (index == 0) {
				contrast = 0;
			}
			else {
				level = pStimParams->maxValue;
				for (c = contrasts - 1; c > index; c--) {
					level *= contrastFactor;
				}
				contrast = level;
			}
		}
	}
	return(contrast);
}
