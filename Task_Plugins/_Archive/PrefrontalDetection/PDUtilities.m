//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "PD.h"
#import "PDUtilities.h"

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

@implementation PDUtilities

+ (void)announceEvents;
{
    long lValue;
	char *idString = "PrefrontalDetection Version 1.0";
	
    [self reset];
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)[PDUtilities getBehaviorSetting]];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
    lValue = [[task defaults] integerForKey:PDRespTimeMSKey];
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
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:PDBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:PDIntertrialMSKey];
    behaviorSetting.intertrialJitterPC = [[task defaults] integerForKey:PDIntertrialJitterPCKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:PDAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:PDFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:PDFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:PDFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:PDRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:PDTooFastMSKey];
	behaviorSetting.maxSaccadeDurMS = [[task defaults] integerForKey:PDSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:PDBreakPunishMSKey];
    behaviorSetting.leftRewardPC = [[task defaults] integerForKey:PDLeftRewardPCKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:PDFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:PDRespWindowWidthDegKey];
	behaviorSetting.trialsToBonus = [[task defaults] floatForKey:PDTrialsToBonusKey];
    behaviorSetting.validRewardAdjustmentMS = [[task defaults] floatForKey:PDValidRewardAdjustmentMSKey];
    behaviorSetting.invalidRewardAdjustmentMS = [[task defaults] floatForKey: PDInvalidRewardAdjustmentMSKey];
	return &behaviorSetting;
}


+ (StimSetting *)getStimSetting;
{
	static StimSetting stimSetting;
	
	stimSetting.sampleMS =  [[task defaults] integerForKey:PDSampleMSKey];
    stimSetting.testMS =  [[task defaults] integerForKey:PDTestMSKey];
    stimSetting.interstim1MS =  [[task defaults] integerForKey:PDInterstim1MSKey];
    stimSetting.interstim2MS =  [[task defaults] integerForKey:PDInterstim2MSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:PDStimJitterPCKey];
	stimSetting.interstim1JitterPC = [[task defaults] integerForKey:PDInterstim1JitterPCKey];
    stimSetting.interstim2JitterPC = [[task defaults] integerForKey:PDInterstim1JitterPCKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:PDChangeScaleKey];
	stimSetting.orientationChanges =  [[task defaults] integerForKey:PDOrientationChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:PDMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:PDMinDirChangeDegKey];
    stimSetting.goalAlpha =  [[task defaults] floatForKey:PDGoalAlphaKey];
	
	return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:PDEyeToUseKey]) {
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
	long index, changes;
	NSArray *changeArray;
	NPDictionary *entryDict;
	
	changes = [[task defaults] integerForKey:PDOrientationChangesKey];
	blockStatus.numOri = changes + 1;
	blockStatus.validInstructTrials = [[task defaults] integerForKey:PDValidInstructTrialsKey];
    blockStatus.invalidInstructTrials = [[task defaults] integerForKey:PDInvalidInstructTrialsKey];
    blockStatus.validDecoyTrials = [[task defaults] integerForKey: PDValidDecoyTrialsKey];
    blockStatus.invalidDecoyTrials = [[task defaults] integerForKey: PDInvalidDecoyTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:PDBlockLimitKey];
	changeArray = [[task defaults] arrayForKey:PDChangeArrayKey];
    blockStatus.validReps = [[[task defaults] valueForKey:PDValidRepsKey] longValue];
    blockStatus.invalidReps = [[[task defaults] valueForKey:PDInvalidRepsKey] longValue];
	blockStatus.invalidChangeDeg =  [[task defaults] floatForKey:PDInvalidChangeDegKey];
    blockStatus.orientationsDeg[0] = 0.0;
	for (index = 0; index < changes; index++) {
		entryDict = [changeArray objectAtIndex:index];
		blockStatus.orientationsDeg[index+ 1] = [[entryDict valueForKey:PDChangeKey] floatValue];
	}
}

@end
