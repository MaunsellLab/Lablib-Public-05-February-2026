//
//  UtilityFunctions.m
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDS.h"
#import "SDSUtilities.h"
#import "SignalDetection4.h"

#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0

// used in randUnitInterval()
#define kIA                    16807
#define kIM                    2147483647
#define kAM                    (1.0 / kIM)
#define kIQ                    127773
#define kIR                    2836
#define kNTAB                32
#define kNDIV                (1 + (kIM - 1) / kNTAB)
#define kEPS                1.2e-7
#define kRNMX                (1.0 - kEPS)

enum {kUseLeftEye = 0, kUseRightEye, kUseBothEyes};

@implementation SDSUtilities

+ (void)announceEvents;
{
    long lValue;
    char *idString = "SignalDetection4 Version 1.0";
    
    [self reset];
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

    [task.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[SDSUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDSUtilities getStimSetting]];
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr)[SDSUtilities opticalTrainParameters:0]];
    [task.dataDoc putEvent:@"gabor0" withData:(Ptr)[[task.stimuli gabor0] gaborData]];
    [task.dataDoc putEvent:@"gabor1" withData:(Ptr)[[task.stimuli gabor1] gaborData]];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSRespTimeMSKey];
    [task.dataDoc putEvent:@"responseTimeMS" withData:&lValue];
}

+ (PulseTrainData  *)opticalTrainParameters:(float)amplitudeMW;
{
    static PulseTrainData data;

    data.amplitude = [task.laserCalibrator calibratedValueFor:amplitudeMW];
    data.DAChannel = [[NSUserDefaults standardUserDefaults] integerForKey:@"SDSLaserDAChannel"];
    data.doGate = [[NSUserDefaults standardUserDefaults] boolForKey:@"SDSDoLaserGate"];
    data.doPulseMarkers = [[NSUserDefaults standardUserDefaults] boolForKey:@"SDSDoLaserMarker"];
    data.durationMS = [[NSUserDefaults standardUserDefaults] integerForKey:@"SDSPulseTrainDurMS"];
    data.frequencyHZ = [[NSUserDefaults standardUserDefaults] floatForKey:@"SDSLaserFreqHz"];
    data.fullRangeV = kLLITC18DAVoltageRangeV;
    data.gateBit = [[NSUserDefaults standardUserDefaults] integerForKey:@"SDSLaserGateBit"];
    data.gatePorchMS = kMinGatePorchMS;
    data.pulseBiphasic = NO;
    data.pulseMarkerBit = [[NSUserDefaults standardUserDefaults] integerForKey:@"SDSLaserMarkerBit"];
    data.pulseType = kVoltagePulses;
    data.pulseWidthUS = [[NSUserDefaults standardUserDefaults] integerForKey:@"SDSLaserPulseWidthMS"] * 1000.0;
    data.UAPerV = 0;
    return &data;
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [self reset];
    }
    else {
        resetFlag = YES;
    }
}

+ (void)reset;
{
    long resetType = 0;
    
    [task.dataDoc putEvent:@"reset" withData:&resetType];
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
    
    behaviorSetting.blocks =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSBlockLimitKey];
    behaviorSetting.intertrialMS =  [[NSUserDefaults standardUserDefaults] integerForKey:SDSIntertrialMSKey];
    behaviorSetting.intertrialJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:SDSIntertrialJitterPCKey];
    behaviorSetting.acquireMS =  [[NSUserDefaults standardUserDefaults] integerForKey:SDSAcquireMSKey];
    behaviorSetting.fixGraceMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixGraceMSKey];
    behaviorSetting.fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixateMSKey];
    behaviorSetting.fixateJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixJitterPCKey];
    behaviorSetting.responseTimeMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSRespTimeMSKey];
    behaviorSetting.tooFastMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSTooFastMSKey];
    behaviorSetting.minSaccadeDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [[NSUserDefaults standardUserDefaults] integerForKey:SDSBreakPunishMSKey];
    behaviorSetting.leftRewardPC = [[NSUserDefaults standardUserDefaults] integerForKey:SDSLeftRewardPCKey];
    behaviorSetting.fixWinWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SDSFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:SDSRespWindowWidthDegKey];
    behaviorSetting.trialsToBonus = [[NSUserDefaults standardUserDefaults] floatForKey:SDSTrialsToBonusKey];
    behaviorSetting.validRewardAdjustmentMS = [[NSUserDefaults standardUserDefaults] floatForKey:SDSValidRewardAdjustmentMSKey];
    behaviorSetting.invalidRewardAdjustmentMS = [[NSUserDefaults standardUserDefaults] floatForKey: SDSInvalidRewardAdjustmentMSKey];
    return &behaviorSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.sampleMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSSampleMSKey];
    stimSetting.testMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSTestMSKey];
    stimSetting.interstimMS =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInterstimMSKey];
    stimSetting.targetSpotDelayMS =  [[NSUserDefaults standardUserDefaults] integerForKey:SDSTargetSpotDelayMSKey];
    stimSetting.targetSpotDelayJitterPC=  [[NSUserDefaults standardUserDefaults] integerForKey:SDSTargetSpotDelayJitterPCKey];
    stimSetting.fixOffDelayMS =  [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixOffDelayMSKey];
    stimSetting.fixOffDelayJitterPC=  [[NSUserDefaults standardUserDefaults] integerForKey:SDSFixOffDelayJitterPCKey];
    stimSetting.stimDurJitterPC =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSStimJitterPCKey];
    stimSetting.interstimJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInterstimJitterPCKey];
    stimSetting.changeScale =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSChangeScaleKey];
    stimSetting.orientationChanges =  [[NSUserDefaults standardUserDefaults] integerForKey:kSDSOrientationChangesKey];
    stimSetting.maxChangeDeg =  [[NSUserDefaults standardUserDefaults] floatForKey:kSDSMaxDirChangeDegKey];
    stimSetting.minChangeDeg =  [[NSUserDefaults standardUserDefaults] floatForKey:kSDSMinDirChangeDegKey];
    stimSetting.wrongTargetAlpha =  [[NSUserDefaults standardUserDefaults] floatForKey:kSDSWrongTargetAlphaKey];
    stimSetting.nonTargetCueAlpha =  [[NSUserDefaults standardUserDefaults] floatForKey:kSDSNonTargetCueAlphaKey];
    stimSetting.targetCueAlpha =  [[NSUserDefaults standardUserDefaults] floatForKey:kSDSTargetCueAlphaKey];
    
    return &stimSetting;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:SDSEyeToUseKey]) {
        case kUseLeftEye:
        default:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
            break;
        case kUseBothEyes:
            inWindow = [window inWindowDeg:(task.currentEyesDeg)[kLeftEye]] &&
            [window inWindowDeg:(task.currentEyesDeg)[kRightEye]];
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
    long index, changes, validNonmatchReps, invalidNonmatchReps, validStimNonmatchReps, invalidStimNonmatchReps;
    NSArray *changeArray;
    NSDictionary *entryDict = nil;
    enum AttendType attentionType = (enum AttendType)[[NSUserDefaults standardUserDefaults] integerForKey:kSDSAttentionTypeKey];
    
    changes = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSOrientationChangesKey];
    IDBlockStatus.numOri = changes + 1;               // include no change as 0 degrees.
    IDBlockStatus.validInstructTrials = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSValidInstructTrialsKey];
    IDBlockStatus.invalidInstructTrials = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInvalidInstructTrialsKey];
    IDBlockStatus.validDecoyTrials = [[NSUserDefaults standardUserDefaults] integerForKey: kSDSValidDecoyTrialsKey];
    IDBlockStatus.invalidDecoyTrials = [[NSUserDefaults standardUserDefaults] integerForKey: kSDSInvalidDecoyTrialsKey];
    IDBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSBlockLimitKey];
    
    // load orientationDeg.  We set index 0 to 0° always (a match) and 1 to numOri to the changes.
    changeArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kSDSChangeArrayKey];
    validNonmatchReps = invalidNonmatchReps = validStimNonmatchReps = invalidStimNonmatchReps = 0;
    for (index = 0; index < changes; index++) {
        entryDict = changeArray[index];
        IDBlockStatus.orientationsDeg[index + 1] = [[entryDict valueForKey:kSDSChangeKey] floatValue];
        if (attentionType == kSelect) {
            IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDSValidRepsKey] floatValue];
            IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDSValidStimRepsKey] floatValue];
            IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDSInvalidRepsKey] floatValue];
            IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDSInvalidStimRepsKey] floatValue];
        }
        else if (attentionType == kEffort) {
            if (attendLoc == 0) {
                IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDSValidRepsLEKey] floatValue];
                IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDSValidStimRepsLEKey] floatValue];
                IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDSInvalidRepsLEKey] floatValue];
                IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDSInvalidStimRepsLEKey] floatValue];
            }
            else if (attendLoc == 1) {
                IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDSValidRepsHEKey] floatValue];
                IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDSValidStimRepsHEKey] floatValue];
                IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDSInvalidRepsHEKey] floatValue];
                IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDSInvalidStimRepsHEKey] floatValue];
            }
        
        }
        validNonmatchReps += IDBlockStatus.validReps[index + 1];
        validStimNonmatchReps += IDBlockStatus.validStimReps[index + 1];
        invalidNonmatchReps += IDBlockStatus.invalidReps[index + 1];
        invalidStimNonmatchReps += IDBlockStatus.invalidStimReps[index + 1];

    }
    IDBlockStatus.orientationsDeg[0] = 0.0;
    IDBlockStatus.validReps[0] = validNonmatchReps;                   // make number matches == number non-matches
    IDBlockStatus.validStimReps[0] = validStimNonmatchReps;           // make number matches == number non-matches
    IDBlockStatus.invalidReps[0] = invalidNonmatchReps;               // make number matches == number non-matches
    IDBlockStatus.invalidStimReps[0] = invalidStimNonmatchReps;       // make number matches == number non-matches
    IDBlockStatus.repsPerSide = 4 * (IDBlockStatus.validReps[0] + IDBlockStatus.validStimReps[0] +
                                    IDBlockStatus.invalidReps[0] + IDBlockStatus.invalidStimReps[0]);
}

@end
