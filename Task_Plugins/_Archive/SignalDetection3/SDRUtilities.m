//
//  UtilityFunctions.m
//  Experiment
//
//  Copyright (c) 2006. All rights reserved.
//

#import "SDR.h"
#import "SDRUtilities.h"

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

@implementation SDRUtilities

+ (void)announceEvents;
{
    long lValue;
	char *idString = "SignalDetection3 Version 1.0";
	
    [self reset];
 	[[task dataDoc] putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[[task dataDoc] putEvent:@"behaviorSetting" withData:(Ptr)[SDRUtilities getBehaviorSetting]];
	[[task dataDoc] putEvent:@"stimSetting" withData:(Ptr)[SDRUtilities getStimSetting]];
	[[task dataDoc] putEvent:@"gabor0" withData:(Ptr)[[stimuli gabor0] gaborData]];
	[[task dataDoc] putEvent:@"gabor1" withData:(Ptr)[[stimuli gabor1] gaborData]];
    lValue = [[task defaults] integerForKey:SDRRespTimeMSKey];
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
	
	behaviorSetting.blocks =  [[task defaults] integerForKey:SDRBlockLimitKey];
	behaviorSetting.intertrialMS =  [[task defaults] integerForKey:SDRIntertrialMSKey];
    behaviorSetting.intertrialJitterPC = [[task defaults] integerForKey:SDRIntertrialJitterPCKey];
	behaviorSetting.acquireMS =  [[task defaults] integerForKey:SDRAcquireMSKey];
	behaviorSetting.fixGraceMS = [[task defaults] integerForKey:SDRFixGraceMSKey];
	behaviorSetting.fixateMS = [[task defaults] integerForKey:SDRFixateMSKey];
	behaviorSetting.fixateJitterPC = [[task defaults] integerForKey:SDRFixJitterPCKey];
	behaviorSetting.responseTimeMS = [[task defaults] integerForKey:SDRRespTimeMSKey];
	behaviorSetting.tooFastMS = [[task defaults] integerForKey:SDRTooFastMSKey];
	behaviorSetting.minSaccadeDurMS = [[task defaults] integerForKey:SDRSaccadeTimeMSKey];
	behaviorSetting.breakPunishMS = [[task defaults] integerForKey:SDRBreakPunishMSKey];
    behaviorSetting.leftRewardPC = [[task defaults] integerForKey:SDRLeftRewardPCKey];
	behaviorSetting.fixWinWidthDeg = [[task defaults] floatForKey:SDRFixWindowWidthDegKey];
	behaviorSetting.respWinWidthDeg = [[task defaults] floatForKey:SDRRespWindowWidthDegKey];
	behaviorSetting.trialsToBonus = [[task defaults] floatForKey:SDRTrialsToBonusKey];
    behaviorSetting.validRewardAdjustmentMS = [[task defaults] floatForKey:SDRValidRewardAdjustmentMSKey];
    behaviorSetting.invalidRewardAdjustmentMS = [[task defaults] floatForKey: SDRInvalidRewardAdjustmentMSKey];
	return &behaviorSetting;
}


+ (StimSetting *)getStimSetting;
{
	static StimSetting stimSetting;
	
	stimSetting.sampleMS =  [[task defaults] integerForKey:SDRSampleMSKey];
    stimSetting.testMS =  [[task defaults] integerForKey:SDRTestMSKey];
    stimSetting.interstim1MS =  [[task defaults] integerForKey:SDRInterstim1MSKey];
    stimSetting.interstim2MS =  [[task defaults] integerForKey:SDRInterstim2MSKey];
	stimSetting.stimDurJitterPC =  [[task defaults] integerForKey:SDRStimJitterPCKey];
	stimSetting.interstim1JitterPC = [[task defaults] integerForKey:SDRInterstim1JitterPCKey];
    stimSetting.interstim2JitterPC = [[task defaults] integerForKey:SDRInterstim1JitterPCKey];
	stimSetting.changeScale =  [[task defaults] integerForKey:SDRChangeScaleKey];
	stimSetting.orientationChanges =  [[task defaults] integerForKey:SDROrientationChangesKey];
	stimSetting.maxChangeDeg =  [[task defaults] floatForKey:SDRMaxDirChangeDegKey];
	stimSetting.minChangeDeg =  [[task defaults] floatForKey:SDRMinDirChangeDegKey];
    stimSetting.targetSpotAlpha =  [[task defaults] floatForKey:SDRTargetSpotAlphaKey];
	
	return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[task defaults] integerForKey:SDREyeToUseKey]) {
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
    long index, changes, validNonmatchReps, invalidNonmatchReps;
    NSArray *changeArray;
    NSDictionary *entryDict;
    
    changes = [[task defaults] integerForKey:SDROrientationChangesKey];
    blockStatus.numOri = changes + 1;               // include no change as 0 degrees.
    blockStatus.validInstructTrials = [[task defaults] integerForKey:SDRValidInstructTrialsKey];
    blockStatus.invalidInstructTrials = [[task defaults] integerForKey:SDRInvalidInstructTrialsKey];
    blockStatus.validDecoyTrials = [[task defaults] integerForKey: SDRValidDecoyTrialsKey];
    blockStatus.invalidDecoyTrials = [[task defaults] integerForKey: SDRInvalidDecoyTrialsKey];
    blockStatus.blockLimit = [[task defaults] integerForKey:SDRBlockLimitKey];
    
    // load orientationDeg.  We set index 0 to 0° always (a match) and 1-numOri+1 to the changes.
    
    changeArray = [[task defaults] arrayForKey:SDRChangeArrayKey];
    for (index = validNonmatchReps = invalidNonmatchReps = 0; index < changes; index++) {
        entryDict = [changeArray objectAtIndex:index];
        blockStatus.orientationsDeg[index + 1] = [[entryDict valueForKey:SDRChangeKey] floatValue];
        blockStatus.validReps[index + 1] = [[entryDict valueForKey:SDRValidRepsKey] floatValue];
        blockStatus.invalidReps[index + 1] = [[entryDict valueForKey:SDRInvalidRepsKey] floatValue];
        validNonmatchReps += blockStatus.validReps[index + 1];
        invalidNonmatchReps += blockStatus.invalidReps[index + 1];
    }
    blockStatus.orientationsDeg[0] = 0.0;
    blockStatus.validReps[0] = validNonmatchReps;                   // make number matches == number non-matches
    blockStatus.invalidReps[0] = invalidNonmatchReps;               // make number matches == number non-matches
}

@end
