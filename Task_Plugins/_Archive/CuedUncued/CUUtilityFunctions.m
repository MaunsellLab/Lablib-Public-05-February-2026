//
//  CUUtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CU.h"
#import "CUUtilityFunctions.h"

#define kC50Squared			0.09
#define kDrivenRate			100.0
#define kSpontRate			5.0

#import "CUIdleState.h"

@implementation CUUtilityFunctions


+ (long)cueStateMapping:(long)cueState;
{
    long cueMapping[kCueStates] = {0, 2, 0, 1, 2, 1};     // left, both, both, left, right, both, both, right

    return cueMapping[cueState];
}

+ (BOOL)isCued:(long)cueState;
{
    return (cueState != 1 && cueState != 4);
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure. NB: We take a shortcut for the uncued trials, and put the same (valid) counts in the
// valid and invalid fields, treating valids as change on the left, and invalid as change on the right (with
// neither cued.

+ (void)loadBlockParameters;
{
	long index;
	NSArray *changeArray;
	NSDictionary *entryDict;
	
	blockStatus.numChanges = [[task defaults] integerForKey:CUOriChangesKey];
	blockStatus.instructTrials = [[task defaults] integerForKey:CUInstructionTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:CUBlockLimitKey];
    changeArray = [[task defaults] arrayForKey:CUChangeDirArrayKey];
    for (index = 0; index < blockStatus.numChanges; index++) {
        entryDict = [changeArray objectAtIndex:index];
        (blockStatus.changes)[index] = [[entryDict valueForKey:CUChangeKey] floatValue];
        blockStatus.validReps[index] = [[entryDict valueForKey:CUValidRepsKey] longValue];
        if ([CUUtilityFunctions isCued:blockStatus.cueState]) {
            blockStatus.invalidReps[index] = [[entryDict valueForKey:CUInvalidRepsKey] longValue];
        }
        else {
            blockStatus.invalidReps[index] = blockStatus.validReps[index];
       }
    }
}

@end

void announceEvents(void) {

    long lValue;
	char *idString = "CuedUncued Version 1.0";
	
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [CUUtilityFunctions loadBlockParameters];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)getBehaviorSetting()];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)getStimSetting()];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];

    lValue = [[task defaults] integerForKey:CUTemporalFreqHzKey];
	[[task dataDoc] putEvent:@"temporalFreqHz" withData:&lValue];
    lValue = [[task defaults] integerForKey:CURespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:&lValue];
	lValue = [[task defaults] integerForKey:CUMaxTargetMSKey];
	[[task dataDoc] putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
	lValue = [[task defaults] integerForKey:CUMinTargetMSKey];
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
            [[task defaults] floatForKey:CUDriftAllowedDegKey];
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
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:CUBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:CUIntertrialMSKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:CUAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:CUFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:CUFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:CUFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:CURespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:CUTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:CUSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:CUBreakPunishMSKey];
	behaviorSetting.rewardSchedule = kRewardVariable;                 // Set to always variable
	behaviorSetting.rewardMS = [[task defaults] integerForKey:CURewardMSKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:CUFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:CURespWindowWidthDegKey];
	
	return &behaviorSetting;
}


StimSetting *getStimSetting(void) {

	static StimSetting stimSetting;
	
	stimSetting.temporalFreqHz =  [[task defaults] integerForKey:CUTemporalFreqHzKey];
	stimSetting.stimDistribution =  [[task defaults] integerForKey:CUStimDistributionKey];
	stimSetting.minTargetOnTimeMS = [[task defaults] integerForKey:CUMinTargetMSKey];
	stimSetting.meanTargetOnTimeMS = [[task defaults] integerForKey:CUMeanTargetMSKey];
	stimSetting.maxTargetOnTimeMS = [[task defaults] integerForKey:CUMaxTargetMSKey];
	stimSetting.changeDirScale =  [[task defaults] integerForKey:CUChangeDirScaleKey];
	stimSetting.dirChanges =  [[task defaults] integerForKey:CUOriChangesKey];
	stimSetting.maxDirChangeDeg =  [[task defaults] floatForKey:CUMaxDirChangeDegKey];
	stimSetting.minDirChangeDeg =  [[task defaults] floatForKey:CUMinDirChangeDegKey];
	stimSetting.changeSFScale =  [[task defaults] integerForKey:CUChangeSFScaleKey];
	stimSetting.SFChanges =  [[task defaults] integerForKey:CUSFChangesKey];
	stimSetting.maxSFChangeCPD =  [[task defaults] floatForKey:CUMaxSFChangeCPDKey];
	stimSetting.minSFChangeCPD =  [[task defaults] floatForKey:CUMinSFChangeCPDKey];
	stimSetting.changeRemains =  [[task defaults] boolForKey:CUChangeRemainKey];
	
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
	



