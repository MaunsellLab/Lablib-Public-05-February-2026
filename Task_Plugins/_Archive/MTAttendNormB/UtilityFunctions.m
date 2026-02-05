//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTANB.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.0225
#define kDrivenRate			100.0
#define kSpontRate			15.0

void announceEvents(void) {

    long lValue;
    long floatValue;
	char *idString = "MTAttendNormB Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];
    floatValue = [[task defaults] floatForKey:MTANBEccentricityDegKey];
	[[task dataDoc] putEvent:@"eccentricityDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTANBPolarAngleDegKey];
	[[task dataDoc] putEvent:@"polarAngleDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTANBSeparationDegKey];
	[[task dataDoc] putEvent:@"separationDeg" withData:(Ptr)&floatValue];

    lValue = [[task defaults] integerForKey:MTANBStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANBInterstimMSKey];
	[[task dataDoc] putEvent:@"interstimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANBInterstimMSKey];
	[[task dataDoc] putEvent:@"stimLeadMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANBStimLeadMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANBTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTANBTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MTANBStimRepsPerBlockKey];
	[[task dataDoc] putEvent:@"stimRepsPerBlock" withData:(void *)&lValue];
}

 NSPoint azimuthAndElevationForStimIndex(long index)
 {
	float polarAngleDeg, eccentricityDeg, separationDeg;
	NSPoint aziEle;

	eccentricityDeg = [[task defaults] floatForKey:MTANBEccentricityDegKey];
	separationDeg = [[task defaults] floatForKey:MTANBSeparationDegKey];
	 polarAngleDeg = [[task defaults] floatForKey:MTANBPolarAngleDegKey]; 
	 switch (index) {
		 case kInGabor0:
			 polarAngleDeg += separationDeg / 2.0;
			 break;
		 case kInGabor1:
			 polarAngleDeg -= separationDeg / 2.0;
			 break;
		 case kOutGabor:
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
	return (state < kAttOutPreferred) ? 2 : [[task defaults] integerForKey:MTANBContrastsKey];
}
	
StimParams *getStimParams(void)
{
	static StimParams params;
	
	params.levels = [[task defaults] integerForKey:MTANBContrastsKey];
	params.maxValue = [[task defaults] floatForKey:MTANBMaxContrastKey];
	params.factor = [[task defaults] floatForKey:MTANBContrastFactorKey];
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
	
	contrasts = [[task defaults] integerForKey:MTANBContrastsKey];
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

float spikeRateFromStimDesc(StimDesc *pSD) {

	float prefContrastPC, nullContrastPC, preferredResp, nullResp, resp;
	float maxContrast = [[task defaults] floatForKey:MTANBMaxContrastKey];
	
	if (pSD->dirTypes[kAttInLoc0] == kPreferredDirection) {
		prefContrastPC = pSD->contrastsPC[kAttInLoc0];
		nullContrastPC = pSD->contrastsPC[kAttInLoc1];
	}
	else {
		prefContrastPC = pSD->contrastsPC[kAttInLoc1];
		nullContrastPC = pSD->contrastsPC[kAttInLoc0];
	}
	preferredResp = spikeRateFromStimValue(prefContrastPC / maxContrast);
	nullResp = spikeRateFromStimValue(nullContrastPC / maxContrast);
	nullResp = (nullResp - kSpontRate) / 5.0 + kSpontRate;
	if (prefContrastPC == 0 && nullContrastPC == 0) {
		resp = kSpontRate;
	}
	else {
		resp = (preferredResp * prefContrastPC + nullResp * nullContrastPC) / (prefContrastPC + nullContrastPC);
	}
	if (pSD->attendLoc == kAttInLoc0) {
		if (pSD->dirTypes[kAttInLoc0] == kPreferredDirection) {
			resp *= 1.5;
		}
	}
	else if (pSD->attendLoc == kAttInLoc1) {
		if (pSD->dirTypes[kAttInLoc1] == kPreferredDirection) {
			resp *= 1.5;
		}
	}
//	NSLog(@"prefPC: %3.0f nullPC: %3.0f  prefRate %3.0f nullRate %3.0f     rate %3.0f", 
//		  prefContrastPC, nullContrastPC, preferredResp, nullResp, resp);
	return resp;
}

// Return the number of stimulus repetitions in a block (kNumStim * repsPerBlock * contrasts)  

long stimPerBlock(void) {

	return kNumStim * [[task defaults] integerForKey:MTANBStimRepsPerBlockKey] * 
									[[task defaults] integerForKey:MTANBContrastsKey];
}

// Return the number of stimuli completed in the current block  

long stimDoneThisBlock(long blocksDone) {

	long state, c0, c1, contrasts, reps, done[kNumStates], totalDone;
	
	contrasts = [[task defaults] integerForKey:MTANBContrastsKey];
	reps = [[task defaults] integerForKey:MTANBStimRepsPerBlockKey];
	for (state = totalDone = 0; state < kNumStates; state++) {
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

	blockStatus.statesPerBlock = kNumStates;
	blockStatus.blockLimit = [[task defaults] integerForKey:MTANBBlockLimitKey];
	for (state = 0; state < kNumStates; state++) {
		blockStatus.contrastsPerState[state] = getContrastsPerState(state);
		blockStatus.presPerState[state] = blockStatus.contrastsPerState[state] * blockStatus.contrastsPerState[state]
									* [[task defaults] integerForKey:MTANBStimRepsPerBlockKey];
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
			for (state = 0; state < kNumStates; state++) {
				blockStatus.doneStates[state] = 0;
			}
			blockStatus.statesDoneThisBlock = 0;
			blockStatus.attendState = rand() % kNumStates;
		}
		else {
			if (blockStatus.attendLoc < kAttOutPreferred) {				// from RF, can do anything
				while (blockStatus.doneStates[blockStatus.attendState] > 0) {
					blockStatus.attendState = rand() % kNumStates;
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
