//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDT.h"
#import "SDTUtilities.h"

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

@implementation SDTUtilities

+ (void)announceEvents;
{
    long lValue;
	char *idString = "SignalDetection2 Version 1.0";
	
    [self reset];
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)[SDTUtilities getBehaviorSetting]];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
    lValue = [[task defaults] integerForKey:SDTRespTimeMSKey];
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
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:SDTBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:SDTIntertrialMSKey];
    behaviorSetting.intertrialJitterPC = [[task defaults] integerForKey:SDTIntertrialJitterPCKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:SDTAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:SDTFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:SDTFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:SDTFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:SDTRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:SDTTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:SDTSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:SDTBreakPunishMSKey];
    behaviorSetting.leftRewardPC = [[task defaults] integerForKey:SDTLeftRewardPCKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:SDTFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:SDTRespWindowWidthDegKey];
	behaviorSetting.trialsToBonus = [[task defaults] floatForKey:SDTTrialsToBonusKey];
    behaviorSetting.validRewardAdjustmentMS = [[task defaults] floatForKey:SDTValidRewardAdjustmentMSKey];
    behaviorSetting.invalidRewardAdjustmentMS = [[task defaults] floatForKey: SDTInvalidRewardAdjustmentMSKey];
	return &behaviorSetting;
}


+ (StimSetting *)getStimSetting;
{
	static StimSetting stimSetting;
	
	stimSetting.sampleMS =  [[task defaults] integerForKey:SDTSampleMSKey];
    stimSetting.testMS =  [[task defaults] integerForKey:SDTTestMSKey];
    stimSetting.interstim1MS =  [[task defaults] integerForKey:SDTInterstim1MSKey];
    stimSetting.interstim2MS =  [[task defaults] integerForKey:SDTInterstim2MSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:SDTStimJitterPCKey];
	stimSetting.interstim1JitterPC = [[task defaults] integerForKey:SDTInterstim1JitterPCKey];
    stimSetting.interstim2JitterPC = [[task defaults] integerForKey:SDTInterstim1JitterPCKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:SDTChangeScaleKey];
	stimSetting.orientationChanges =  [[task defaults] integerForKey:SDTOrientationChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:SDTMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:SDTMinDirChangeDegKey];
    stimSetting.targetSpotAlpha =  [[task defaults] floatForKey:SDTTargetSpotAlphaKey];
	
	return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:SDTEyeToUseKey]) {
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

+ (void)updateBlockStatus;
{
	long index, changes;
	NSArray *changeArray;
	NSDictionary *entryDict;
	
	changes = [[task defaults] integerForKey:SDTOrientationChangesKey];
	blockStatus.numOri = changes + 1;
	blockStatus.validInstructTrials = [[task defaults] integerForKey:SDTValidInstructTrialsKey];
    blockStatus.invalidInstructTrials = [[task defaults] integerForKey:SDTInvalidInstructTrialsKey];
    blockStatus.validDecoyTrials = [[task defaults] integerForKey: SDTValidDecoyTrialsKey];
    blockStatus.invalidDecoyTrials = [[task defaults] integerForKey: SDTInvalidDecoyTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:SDTBlockLimitKey];
	changeArray = [[task defaults] arrayForKey:SDTChangeArrayKey];
    blockStatus.validReps = [[[task defaults] valueForKey:SDTOLDValidRepsKey] longValue];
    blockStatus.invalidReps = [[[task defaults] valueForKey:SDTOLDInvalidRepsKey] longValue];
	blockStatus.invalidChangeDeg =  [[task defaults] floatForKey:SDTInvalidChangeDegKey];
    blockStatus.orientationsDeg[0] = 0.0;
	for (index = 0; index < changes; index++) {
		entryDict = [changeArray objectAtIndex:index];
		blockStatus.orientationsDeg[index+ 1] = [[entryDict valueForKey:SDTChangeKey] floatValue];
	}
}

@end
