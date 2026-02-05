//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "DC.h"
#import "UtilityFunctions.h"

//#define kC50Squared			0.0225
#define kC50Squared			0.09
#define kDrivenRate			100.0
#define kSpontRate			5.0


void announceEvents(void) {

    long lValue;
	char *idString = "DirectionChange Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:(Ptr)getBlockStatus()];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)getBehaviorSetting()];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)getStimSetting()];
	[[task dataDoc] putEvent:@"gabor" withData:(Ptr)[[stimuli gabor] gaborData]];

    lValue = [[task defaults] integerForKey:DCStimDurationMSKey];
	[[task dataDoc] putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [[task defaults] integerForKey:DCInterstimMSKey];
	[[task dataDoc] putEvent:@"interstimMS" withData:&lValue];
    lValue = [[task defaults] integerForKey:DCRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:&lValue];
	lValue = [[task defaults] integerForKey:DCMaxTargetMSKey];
	[[task dataDoc] putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
	lValue = [[task defaults] integerForKey:DCMinTargetMSKey];
	[[task dataDoc] putEvent:@"minTargetTimeMS" withData:(void *)&lValue];

}

// Convert from eccentricity and polar angle to azimuth and elevation

 NSPoint azimuthAndElevationForStim()
 {
	float polarAngleRad, eccentricityDeg;
	NSPoint aziEle;

	eccentricityDeg = [[task defaults] floatForKey:DCEccentricityDegKey];
	polarAngleRad = [[task defaults] floatForKey:DCPolarAngleDegKey] / kDegPerRadian;
	aziEle.x = eccentricityDeg * cos(polarAngleRad);
	aziEle.y = eccentricityDeg * sin(polarAngleRad);
	return aziEle;
}


// added to calculate cooridinates of surround Gabors	- IK
NSPoint azimuthAndElevationForSurround(long index)
{
	float polarAngleRad, eccentricityDeg, separationDeg;
	float inclinationDeg;
	NSPoint aziEleCenter;
	NSPoint aziEle;

	aziEleCenter = azimuthAndElevationForStim();		// X-Y coordinates of the center Gabor
	eccentricityDeg = [[task defaults] floatForKey:DCSurroundRadiusDegKey];
	inclinationDeg = [[task defaults] floatForKey:DCPolarAngleDegKey];
	separationDeg = 360.0 / [[task defaults] integerForKey:DCNumSurStimKey];
	
	polarAngleRad = (inclinationDeg + separationDeg * index) / kDegPerRadian;
	aziEle.x = eccentricityDeg * cos(polarAngleRad) + aziEleCenter.x;
	aziEle.y = eccentricityDeg * sin(polarAngleRad) + aziEleCenter.y;
	return aziEle;
}


BlockStatus *getBlockStatus(void)
{
	static BlockStatus blockStatus;
	
	long index;
	NSArray *changeArray;
	NSDictionary *entryDict;
	
	blockStatus.changes = [[task defaults] integerForKey:DCDirectionChangesKey];
	changeArray = [[task defaults] arrayForKey:DCChangeArrayKey];
	for (index = 0; index < blockStatus.changes; index++) {
		entryDict = [changeArray objectAtIndex:index];
		(blockStatus.directionChangeDeg)[index] = [[entryDict valueForKey:DCChangeKey] floatValue];
		blockStatus.repetitions[index] = [[entryDict valueForKey:DCRepetitionsKey] longValue];
	}
	return &blockStatus;
}

/*
long repsDoneAtLoc(long loc) {

	long index, done;
	
	for (index = 0, done = LONG_MAX; index < [[task defaults] integerForKey:DCDirectionChangesKey]; index++) {
		done = MIN(done, stimDone[loc][index]);
	}
	return done;
}
*/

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

// Return the number of stimulus repetitions in a block (kLocations * repsPerBlock * contrasts)  
/*
long stimPerBlock(void) {

	return kLocations * [[task defaults] integerForKey:DCStimRepsPerBlockKey] * 
									[[task defaults] integerForKey:DCDirectionChangesKey];
}
*/

void updateBlockStatus(void) {

	long index, repsDone, repsNeeded;
	BlockStatus *pSettings = getBlockStatus();

	blockStatus.changes = pSettings->changes;
	for (index = repsDone = repsNeeded = 0; index < blockStatus.changes; index++) {
		blockStatus.directionChangeDeg[index] = pSettings->directionChangeDeg[index];
		blockStatus.repetitions[index] = pSettings->repetitions[index];
		repsNeeded += pSettings->repetitions[index];
		repsDone += blockStatus.repetitionsDone[index];
	}
	blockStatus.blockLimit = [[task defaults] integerForKey:DCBlockLimitKey];
	if (repsDone >= repsNeeded) {
		blockStatus.blocksDone++;
		for (index = 0; index < blockStatus.changes; index++) {
			blockStatus.repetitionsDone[index] = 0;
		}
	}
}

void updateCatchTrialPC(void) {

	float lambda, catchTrialMaxPC;
	float minTargetS, meanTargetS, maxTargetS, meanRateHz;
	long stimulusMS, interstimMS, maxTargetIndex;

	stimulusMS = [[task defaults] integerForKey:DCStimDurationMSKey]; 
	interstimMS = [[task defaults] integerForKey:DCInterstimMSKey];
	meanRateHz = 1000.0 / (stimulusMS + interstimMS);
	minTargetS = [[task defaults] integerForKey:DCMinTargetMSKey] / 1000.0;
	meanTargetS = [[task defaults] integerForKey:DCMeanTargetMSKey] / 1000.0;
	maxTargetIndex = [[task defaults] integerForKey:DCMaxTargetMSKey] / (stimulusMS + interstimMS);

	lambda = log(2.0) / (meanTargetS - minTargetS + 0.5 / meanRateHz);
	maxTargetS = [[task defaults] integerForKey:DCMaxTargetMSKey] / 1000.0 - minTargetS + 1.0 / meanRateHz;
	catchTrialMaxPC = exp(-lambda * maxTargetS) *100.0;
	
	[[task defaults] setFloat:catchTrialMaxPC forKey:DCCatchTrialMaxPCKey];
	
	if ([[task defaults] floatForKey:DCCatchTrialPCKey] > catchTrialMaxPC)
		[[task defaults] setFloat:catchTrialMaxPC forKey:DCCatchTrialPCKey];
	
}


void updateGaborScaling(void) {

	float factorK, factorX, factorC, surDistFactor;
	float eccentricity, sigma, sf, dist;
	
	eccentricity = [[task defaults] floatForKey:DCEccentricityDegKey];
	factorK = [[task defaults] floatForKey:DCGaborScalingKKey]; 
	factorX = [[task defaults] floatForKey:DCGaborScalingXKey]; 
	factorC = [[task defaults] floatForKey:DCGaborScalingCKey]; 
	surDistFactor = [[task defaults] floatForKey:DCSurDistFactorKey];
	
	sigma = factorK * pow(eccentricity, factorX);
	sf = factorC / sigma;
	dist = surDistFactor * sigma;
	
	[[task defaults] setFloat: sigma forKey: DCGaborSigmaDegKey];
	[[task defaults] setFloat: sf forKey: DCGaborSpatialFreqCPDKey];
	[[task defaults] setFloat: dist forKey: DCSurroundRadiusDegKey];
	
}
	

BehaviorSetting *getBehaviorSetting(void) {

	static BehaviorSetting behaviorSetting;
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:DCBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:DCIntertrialMSKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:DCAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:DCFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:DCFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:DCFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:DCRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:DCTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:DCSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:DCBreakPunishMSKey];
	behaviorSetting.rewardSchedule = [[task defaults] integerForKey:DCRewardScheduleKey];
	behaviorSetting.rewardMS = [[task defaults] integerForKey:DCRewardMSKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:DCFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:DCRespWindowWidthDegKey];
	
	return &behaviorSetting;
}


StimSetting *getStimSetting(void) {

	static StimSetting stimSetting;
	static GaborScaling gaborScaling;
	
	stimSetting.stimDurationMS =  [[task defaults] integerForKey:DCStimDurationMSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:DCStimJitterPCKey];
	stimSetting.interStimMS =  [[task defaults] integerForKey:DCInterstimMSKey];
	stimSetting.interStimJitterPC = [[task defaults] integerForKey:DCInterstimJitterPCKey];
	stimSetting.stimLeadMS = [[task defaults] integerForKey:DCStimLeadMSKey];
	stimSetting.stimSpeedHz = [[task defaults] floatForKey:DCStimulusSpeedHzKey];
	stimSetting.stimDistribution =  [[task defaults] integerForKey:DCStimDistributionKey];
	stimSetting.minTargetOnTimeMS = [[task defaults] integerForKey:DCMinTargetMSKey];
	stimSetting.meanTargetOnTimeMS = [[task defaults] integerForKey:DCMeanTargetMSKey];
	stimSetting.maxTargetOnTimeMS = [[task defaults] integerForKey:DCMaxTargetMSKey];
	stimSetting.eccentricityDeg = [[task defaults] floatForKey:DCEccentricityDegKey];
	stimSetting.polarAngleDeg = [[task defaults] floatForKey:DCPolarAngleDegKey];
	stimSetting.driftDirectionDeg = [[task defaults] floatForKey:DCDirectionDegKey];
	stimSetting.contrastPC =  [[task defaults] floatForKey:DCContrastPCKey];
	stimSetting.numberOfSurrounds = [[task defaults] integerForKey:DCNumSurStimKey];
	stimSetting.surDistanceDeg =  [[task defaults] floatForKey:DCSurroundRadiusDegKey];
	stimSetting.surContrastPC =  [[task defaults] floatForKey:DCSurroundContrastPCKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:DCChangeScaleKey];
	stimSetting.directionChanges =  [[task defaults] integerForKey:DCDirectionChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:DCMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:DCMinDirChangeDegKey];
	stimSetting.changeRemains =  [[task defaults] boolForKey:DCChangeRemainKey];
	
	gaborScaling.factorK = [[task defaults] floatForKey:DCGaborScalingKKey];
	gaborScaling.factorX = [[task defaults] floatForKey:DCGaborScalingXKey];
	gaborScaling.factorC = [[task defaults] floatForKey:DCGaborScalingCKey];
	gaborScaling.surDistFactor = [[task defaults] floatForKey:DCSurDistFactorKey];
	
	
	stimSetting.gaborScaling = gaborScaling;
	
	return &stimSetting;
}



// used in randUnitInterval()
#define kIA					16807
#define kIM					2147483647
#define kAM					(1.0 / kIM)
#define kIQ					127773
#define kIR					2836
#define kNTAB				32
#define kNDIV				(1 + (kIM - 1) / kNTAB)
#define kEPS				1.2e-7
#define kRNMX				(1.0 - kEPS)

float randUnitInterval(long *idum) {

	int j;
	long k;
	static long iy = 0;
	static long iv[kNTAB];
	float temp;	
	
	if (*idum <= 0 || !iy) {
		if (-(*idum) < 1)
			*idum = 1;
		else *idum = -(*idum);
		
		for (j = kNTAB + 7; j >= 0; j--) {
			k = (*idum) / kIQ;
			*idum = kIA * (*idum - k * kIQ) - kIR * k;
			if (*idum < 0)
				*idum += kIM;
			if (j < kNTAB)
				iv[j] = *idum;		
		}
		iy = iv[0];	
	}
	k = (*idum) / kIQ;
	*idum = kIA * (*idum - k * kIQ) - kIR *k;
	
	if (*idum < 0)
		*idum += kIM;	
	j = iy / kNDIV;
	iy = iv[j];
	iv[j] = *idum;
	
	temp = kAM * iy;

	if (temp > kRNMX)
		return kRNMX;
	else
		return temp;
}
	


