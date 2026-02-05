//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "CR.h"
#import "CRUtilities.h"

#define kC50Squared			0.09
#define kDrivenRate			100.0
#define kSpontRate			5.0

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

enum {kUseLeftEye = 0, kUseRightEye, kUseBinocular};

@implementation CRUtilities

+ (void)announceEvents;
{
    long lValue;
	char *idString = "Criterion Version 1.0";
	
    [self reset];
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)[CRUtilities getBehaviorSetting]];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)[CRUtilities getStimSetting]];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
    lValue = [[task defaults] integerForKey:CRRespTimeMSKey];
	[[task dataDoc] putEvent:@"responseTimeMS" withData:&lValue];
}

+ (void)requestReset;
{
    if ([task mode] == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
	[[task dataDoc] putEvent:@"reset" withData:&resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
	double vSquared;
	
	vSquared = normalizedValue * normalizedValue;
	return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

+ (BehaviorSetting *)getBehaviorSetting;
{
	static BehaviorSetting behaviorSetting;
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:CRBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:CRIntertrialMSKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:CRAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:CRFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:CRFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:CRFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:CRRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:CRTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:CRSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:CRBreakPunishMSKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:CRFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:CRRespWindowWidthDegKey];
	
	return &behaviorSetting;
}


+ (StimSetting *)getStimSetting;
{
	static StimSetting stimSetting;
	
	stimSetting.stimDurationMS =  [[task defaults] integerForKey:CRStimDurationMSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:CRStimJitterPCKey];
	stimSetting.interStimMS =  [[task defaults] integerForKey:CRInterstimMSKey];
	stimSetting.interStimJitterPC = [[task defaults] integerForKey:CRInterstimJitterPCKey];
	stimSetting.stimDistribution =  [[task defaults] integerForKey:CRStimDistributionKey];
	stimSetting.minTargetOnTimeMS = [[task defaults] integerForKey:CRMinTargetMSKey];
	stimSetting.meanTargetOnTimeMS = [[task defaults] integerForKey:CRMeanTargetMSKey];
	stimSetting.maxTargetOnTimeMS = [[task defaults] integerForKey:CRMaxTargetMSKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:CRChangeScaleKey];
	stimSetting.orientationChanges =  [[task defaults] integerForKey:CROrientationChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:CRMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:CRMinDirChangeDegKey];
	stimSetting.changeRemains =  [[task defaults] boolForKey:CRChangeRemainKey];
	
	return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:CREyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
        case kUseBinocular:
            inWindow = [window inWindowDeg:([task currentEyesDeg])[kLeftEye]] &&
            [window inWindowDeg:([task currentEyesDeg])[kRightEye]];
            break;
    }
    return inWindow;
}

+ (long)maxTargetIndex;
{
    long stimulusMS, interstimMS, maxTargetMS;
    
	stimulusMS = [[task defaults] integerForKey:CRStimDurationMSKey];
	interstimMS = [[task defaults] integerForKey:CRInterstimMSKey];
	maxTargetMS = [[task defaults] integerForKey:CRMaxTargetMSKey];
	return maxTargetMS / (stimulusMS + interstimMS); 		// last position for target
}

+ (float)randUnitInterval:(long *)idum;
{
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
	

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
	long index;
	NSArray *changeArray;
	NSDictionary *entryDict;
	
	blockStatus.changes = [[task defaults] integerForKey:CROrientationChangesKey];
	blockStatus.instructTrials = [[task defaults] integerForKey:CRInstructionTrialsKey];
    blockStatus.validPrimingTrials = [[task defaults] integerForKey:CRValidPrimingTrialsKey];
    blockStatus.invalidPrimingTrials = [[task defaults] integerForKey:CRInvalidPrimingTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:CRBlockLimitKey];
	changeArray = [[task defaults] arrayForKey:CRChangeArrayKey];
	for (index = 0; index < blockStatus.changes; index++) {
		entryDict = [changeArray objectAtIndex:index];
		(blockStatus.orientationChangeDeg)[index] = [[entryDict valueForKey:CRChangeKey] floatValue];
		blockStatus.validReps[index] = [[entryDict valueForKey:CRValidRepsKey] longValue];
		blockStatus.validReward[index] = [[entryDict valueForKey:CRValidRewardKey] longValue];
		blockStatus.invalidReps[index] = [[entryDict valueForKey:CRInvalidRepsKey] longValue];
		blockStatus.invalidReward[index] = [[entryDict valueForKey:CRInvalidRewardKey] longValue];
	}
}

@end
