//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "MTF.h"
#import "UtilityFunctions.h"

#define kC50Squared			0.0225
#define kPDrivenRate		100.0
#define kNDrivenRate		10.0
#define kSpontRate			15.0

void announceEvents(void) {

    long lValue;
    float floatValue;
	char *idString = "MTFeature Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
 	[[task dataDoc] putEvent:@"displayCalibration" withData:[stimuli displayParameters]];

	lValue = [[task defaults] integerForKey:MTFExpTypeKey];
	[[task dataDoc] putEvent:@"expType" withData:&lValue];
	[[task dataDoc] putEvent:@"contrastStimParams" withData:(Ptr)getStimParams()];
	[[task dataDoc] putEvent:@"randomDots" withData:(Ptr)[[stimuli dots] dotsData]];
    floatValue = [[task defaults] floatForKey:MTFAzimuthDegKey];
	[[task dataDoc] putEvent:@"azimuthDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTFElevationDegKey];
	[[task dataDoc] putEvent:@"elevationDeg" withData:(Ptr)&floatValue];

    lValue = [[task defaults] integerForKey:MTFStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTFInterstimMSKey];
	[[task dataDoc] putEvent:@"interstimMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTFStimLeadMSKey];
	[[task dataDoc] putEvent:@"stimLeadMS" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MTFRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTFTooFastMSKey];
	[[task dataDoc] putEvent:@"tooFastTimeMS" withData:(Ptr)&lValue];
    lValue = [[task defaults] integerForKey:MTFTriesKey];
	[[task dataDoc] putEvent:@"tries" withData:(Ptr)&lValue];
	lValue = [[task defaults] integerForKey:MTFStimRepsPerDirKey];
	[[task dataDoc] putEvent:@"stimRepsPerBlock" withData:(void *)&lValue];
    floatValue = [[task defaults] floatForKey:MTFMaxDirChangeDegKey];
	[[task dataDoc] putEvent:@"maxDirChangeDeg" withData:(Ptr)&floatValue];
    floatValue = [[task defaults] floatForKey:MTFMaxCoherencePCKey];
	[[task dataDoc] putEvent:@"maxCoherencePC" withData:(Ptr)&floatValue];
}

NSPoint azimuthAndElevationForStimIndex(long index)
 {
	NSPoint aziEle;

	 if (index == kAttendedStim) {
		 aziEle.x = -[[task defaults] floatForKey:MTFAzimuthDegKey];
		 aziEle.y = -[[task defaults] floatForKey:MTFElevationDegKey];
	 }
	 else {
		 aziEle.x = [[task defaults] floatForKey:MTFAzimuthDegKey];
		 aziEle.y = [[task defaults] floatForKey:MTFElevationDegKey];
	 }
	return aziEle;
}

extern float contrastFromIndex(short index)
{
	return(valueFromIndex(index, getStimParams()));
}

StimParams *getStimParams(void)
{
	static StimParams params;
	
	params.levels = [[task defaults] integerForKey:MTFContrastsKey];
	params.maxValue = [[task defaults] floatForKey:MTFMaxContrastKey];
	params.factor = [[task defaults] floatForKey:MTFContrastFactorKey];
	return &params;
}

void putBlockDataEvents(long blocksDone)
{
	long value;

	value = stimDoneThisBlock(blocksDone);
	[[task dataDoc] putEvent:@"blockStimDone" withData:(void *)&value];
	[[task dataDoc] putEvent:@"blocksDone" withData:(void *)&blocksDone];
}

long repsDoneAtLoc(long loc) {

	long index, done;
	
	for (index = 0, done = LONG_MAX; index < [[task defaults] integerForKey:MTFContrastsKey]; index++) {
		done = MIN(done, stimDone[loc][index]);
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

float spikeRateFromStimValue(long attendDir, float pContrast, float nContrast) {

	float vSquared, randomRate;
	long n = 0;
	float rate = 0.0;
	float dirFactors[] = {1.200, 0.875};
	
	if (pContrast > 0.0) {
		vSquared = pContrast * pContrast;
		rate += kPDrivenRate *  vSquared / (vSquared + kC50Squared);
		n++;
	}
	if (nContrast > 0.0) {
		vSquared = nContrast * nContrast;
		rate += kNDrivenRate * vSquared / (vSquared + kC50Squared);
		n++;
	}
	if (n > 0) {
		rate = rate / n * dirFactors[attendDir];
	}
	rate += kSpontRate;
	randomRate = (((rand() % 20) - 10) / 10.0 + 1.0);
	return rate * randomRate;
}

// Return the number of stimulus repetitions in a block (kDirections * repsPerBlock * contrasts)  

long stimPerBlock(void) {

	return kDirections * [[task defaults] integerForKey:MTFStimRepsPerDirKey] * 
									[[task defaults] integerForKey:MTFContrastsKey];
}

// Return the number of stimuli completed in the current block  

long stimDoneThisBlock(long blocksDone) {

	long loc, c, contrasts, reps, done[kDirections];
	
	contrasts = [[task defaults] integerForKey:MTFContrastsKey];
	reps = [[task defaults] integerForKey:MTFStimRepsPerDirKey];
	for (loc = 0; loc < kDirections; loc++) {
		for (c = 0, done[loc] = LONG_MAX; c < contrasts; c++) {
			done[loc] = MIN(done[loc], stimDone[loc][c]);
		}
		done[loc] = MIN(done[loc] - blocksDone * reps, (blocksDone + 1) * reps);
	}
	return (done[0] + done[1]);
}

void updateBlockStatus(void) {

	long cPref, cNull, contrasts;

	contrasts = [[task defaults] integerForKey:MTFContrastsKey];
	blockStatus.presentationsPerDir = contrasts * contrasts * [[task defaults] integerForKey:MTFStimRepsPerDirKey]; 
	blockStatus.blockLimit = [[task defaults] integerForKey:MTFBlockLimitKey];
	for (cPref = blockStatus.presentationsDoneThisDir = 0; cPref < contrasts; cPref++) {
		for (cNull = 0; cNull < contrasts; cNull++) {
			blockStatus.presentationsDoneThisDir += stimDone[cPref][cNull];
		}
	}
	if (blockStatus.presentationsDoneThisDir >= blockStatus.presentationsPerDir) {
		for (cPref = 0; cPref < contrasts; cPref++) {
			for (cNull = 0; cNull < contrasts; cNull++) {
				stimDone[cPref][cNull] = 0;
			}
		}
		directionIndex = 1 - directionIndex;				// toggle the direction
		blockStatus.presentationsDoneThisDir = 0;
		if (++blockStatus.dirsDoneThisBlock >= blockStatus.dirsPerBlock) {
			blockStatus.blocksDone++;
			blockStatus.dirsDoneThisBlock = 0;
		}
		blockStatus.instructsDone = 0;						// new instructions trials each direction change
	}
}
	
float valueFromIndex(long index, StimParams *pStimParams)
{
	short c, contrasts;
	float contrast, level, contrastFactor;
	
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
	return(contrast);
}
