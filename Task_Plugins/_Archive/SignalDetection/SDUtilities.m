//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SD.h"
#import "SDUtilities.h"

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

@implementation SDUtilities

+ (void)announceEvents;
{
    long lValue;
	char *idString = "SignalDetection Version 1.0";
	
    [self reset];
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)[SDUtilities getBehaviorSetting]];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)[SDUtilities getStimSetting]];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
    lValue = [[task defaults] integerForKey:SDRespTimeMSKey];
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
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:SDBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:SDIntertrialMSKey];
    behaviorSetting.intertrialJitterPC = [[task defaults] integerForKey:SDIntertrialJitterPCKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:SDAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:SDFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:SDFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:SDFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:SDRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:SDTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:SDSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:SDBreakPunishMSKey];
    behaviorSetting.leftRewardPC = [[task defaults] integerForKey:SDLeftRewardPCKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:SDFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:SDRespWindowWidthDegKey];
	behaviorSetting.trialsToBonus = [[task defaults] floatForKey:SDTrialsToBonusKey];
    behaviorSetting.validRewardAdjustmentMS = [[task defaults] floatForKey:SDValidRewardAdjustmentMSKey];
    behaviorSetting.invalidRewardAdjustmentMS = [[task defaults] floatForKey: SDInvalidRewardAdjustmentMSKey];
	return &behaviorSetting;
}


+ (StimSetting *)getStimSetting;
{
	static StimSetting stimSetting;
	
	stimSetting.sampleMS =  [[task defaults] integerForKey:SDSampleMSKey];
    stimSetting.testMS =  [[task defaults] integerForKey:SDTestMSKey];
    stimSetting.interstim1MS =  [[task defaults] integerForKey:SDInterstim1MSKey];
    stimSetting.interstim2MS =  [[task defaults] integerForKey:SDInterstim2MSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:SDStimJitterPCKey];
	stimSetting.interstim1JitterPC = [[task defaults] integerForKey:SDInterstim1JitterPCKey];
    stimSetting.interstim2JitterPC = [[task defaults] integerForKey:SDInterstim1JitterPCKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:SDChangeScaleKey];
	stimSetting.orientationChanges =  [[task defaults] integerForKey:SDOrientationChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:SDMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:SDMinDirChangeDegKey];
    stimSetting.targetSpotAlpha =  [[task defaults] floatForKey:SDTargetSpotAlphaKey];
	
	return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:SDEyeToUseKey]) {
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
	
	changes = [[task defaults] integerForKey:SDOrientationChangesKey];
	blockStatus.numOri = changes + 1;
	blockStatus.validInstructTrials = [[task defaults] integerForKey:SDValidInstructTrialsKey];
    blockStatus.invalidInstructTrials = [[task defaults] integerForKey:SDInvalidInstructTrialsKey];
    blockStatus.validDecoyTrials = [[task defaults] integerForKey: SDValidDecoyTrialsKey];
    blockStatus.invalidDecoyTrials = [[task defaults] integerForKey: SDInvalidDecoyTrialsKey];
	blockStatus.blockLimit = [[task defaults] integerForKey:SDBlockLimitKey];
	changeArray = [[task defaults] arrayForKey:SDChangeArrayKey];
    blockStatus.validReps = [[[task defaults] valueForKey:SDValidRepsKey] longValue];
    blockStatus.invalidReps = [[[task defaults] valueForKey:SDInvalidRepsKey] longValue];
	blockStatus.invalidChangeDeg =  [[task defaults] floatForKey:SDInvalidChangeDegKey];
    blockStatus.orientationsDeg[0] = 0.0;
	for (index = 0; index < changes; index++) {
		entryDict = [changeArray objectAtIndex:index];
		blockStatus.orientationsDeg[index+ 1] = [[entryDict valueForKey:SDChangeKey] floatValue];
	}
}

@end
