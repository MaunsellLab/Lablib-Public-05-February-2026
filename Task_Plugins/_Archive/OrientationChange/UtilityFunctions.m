//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "OC.h"
#import "UtilityFunctions.h"

//#define kC50Squared			0.0225
#define kC50Squared			0.09
#define kDrivenRate			100.0
#define kSpontRate			5.0


void announceEvents(void) {

    long lValue;
	char *idString = "OrientationChange Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    loadBlockParameters();
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)getBehaviorSetting()];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)getStimSetting()];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];

    lValue = [[task defaults] integerForKey:OCTemporalFreqHzKey];
	[[task dataDoc] putEvent:@"temporalFreqHz" withData:&lValue];
    lValue = [[task defaults] integerForKey:OCRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:&lValue];
	lValue = [[task defaults] integerForKey:OCMaxTargetMSKey];
	[[task dataDoc] putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
	lValue = [[task defaults] integerForKey:OCMinTargetMSKey];
	[[task dataDoc] putEvent:@"minTargetTimeMS" withData:(void *)&lValue];
}

BOOL brokeFixation(LLEyeWindow *fixWindow, NSPoint fixStartDeg) {
    
    NSPoint currentDeg = [task currentEyeDeg];
    
    if ([fixWindow inWindowDeg:currentDeg]) {
        return NO;
    }
    else {
        return sqrt((currentDeg.x - fixStartDeg.x) * (currentDeg.x - fixStartDeg.x) +
                    (currentDeg.y - fixStartDeg.y) * (currentDeg.y - fixStartDeg.y)) > 
            [[task defaults] floatForKey:OCDriftAllowedDegKey];
    }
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


BehaviorSetting *getBehaviorSetting(void) {

	static BehaviorSetting behaviorSetting;
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:OCBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:OCIntertrialMSKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:OCAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:OCFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:OCFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:OCFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:OCRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:OCTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:OCSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:OCBreakPunishMSKey];
	behaviorSetting.rewardSchedule = kRewardVariable;                 // Set to always variable
	behaviorSetting.rewardMS = [[task defaults] integerForKey:OCRewardMSKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:OCFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:OCRespWindowWidthDegKey];
	
	return &behaviorSetting;
}


StimSetting *getStimSetting(void) {

	static StimSetting stimSetting;
	
	stimSetting.temporalFreqHz =  [[task defaults] integerForKey:OCTemporalFreqHzKey];
	stimSetting.stimDistribution =  [[task defaults] integerForKey:OCStimDistributionKey];
	stimSetting.minTargetOnTimeMS = [[task defaults] integerForKey:OCMinTargetMSKey];
	stimSetting.meanTargetOnTimeMS = [[task defaults] integerForKey:OCMeanTargetMSKey];
	stimSetting.maxTargetOnTimeMS = [[task defaults] integerForKey:OCMaxTargetMSKey];
	stimSetting.changeDirScale =  [[task defaults] integerForKey:OCChangeDirScaleKey];
	stimSetting.dirChanges =  [[task defaults] integerForKey:OCOriChangesKey];
	stimSetting.maxDirChangeDeg =  [[task defaults] floatForKey:OCMaxDirChangeDegKey];
	stimSetting.minDirChangeDeg =  [[task defaults] floatForKey:OCMinDirChangeDegKey];
	stimSetting.changeSFScale =  [[task defaults] integerForKey:OCChangeSFScaleKey];
	stimSetting.SFChanges =  [[task defaults] integerForKey:OCSFChangesKey];
	stimSetting.maxSFChangeCPD =  [[task defaults] floatForKey:OCMaxSFChangeCPDKey];
	stimSetting.minSFChangeCPD =  [[task defaults] floatForKey:OCMinSFChangeCPDKey];
	stimSetting.changeRemains =  [[task defaults] boolForKey:OCChangeRemainKey];
	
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
	j = (int)iy / kNDIV;
	iy = iv[j];
	iv[j] = *idum;
	
	temp = kAM * iy;

	if (temp > kRNMX)
		return kRNMX;
	else
		return temp;
}
	

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

void loadBlockParameters(void)
{
	long index, taskIndex;
	NSArray *changeArray;
	NSDictionary *entryDict;
    NSString *arrayKeys[kTasks] = {OCChangeDirArrayKey, OCChangeSFArrayKey};
	
	blockStatus.numChanges[kOri] = [[task defaults] integerForKey:OCOriChangesKey];
    if (blockStatus.numChanges[kOri] == 0) {                // force to other task if there are no changes requested
        blockStatus.taskType = trial.taskType = kSF;
    }
	blockStatus.numChanges[kSF] = [[task defaults] integerForKey:OCSFChangesKey];
    if (blockStatus.numChanges[kSF] == 0) {                // both being zero is checked in intertrial
        blockStatus.taskType = trial.taskType = kOri;
    }
	blockStatus.instructTrials = [[task defaults] integerForKey:OCInstructionTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:OCBlockLimitKey];
    for (taskIndex = kOri; taskIndex < kTasks; taskIndex++) {
        changeArray = [[task defaults] arrayForKey:arrayKeys[taskIndex]];
        for (index = 0; index < blockStatus.numChanges[taskIndex]; index++) {
            entryDict = [changeArray objectAtIndex:index];
            (blockStatus.changes[taskIndex])[index] = [[entryDict valueForKey:OCChangeKey] floatValue];
            blockStatus.validReps[taskIndex][index] = [[entryDict valueForKey:OCValidRepsKey] longValue];
            blockStatus.invalidReps[taskIndex][index] = [[entryDict valueForKey:OCInvalidRepsKey] longValue];
        }
    }
}


