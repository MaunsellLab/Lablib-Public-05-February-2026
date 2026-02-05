//
// UtilityFunctions.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDT.h"
#import "SDTUtilities.h"
#import "SignalDetection5.h"

#define kC50Squared         0.09
#define kDrivenRate         100.0
#define kSpontRate          5.0
#define kMinGatePorchMS     25

// used in randUnitInterval()
#define kIA                 16807
#define kIM                 2147483647
#define kAM                 (1.0 / kIM)
#define kIQ                 127773
#define kIR                 2836
#define kNTAB               32
#define kNDIV               (1 + (kIM - 1) / kNTAB)
#define kEPS                1.2e-7
#define kRNMX               (1.0 - kEPS)

@implementation SDTUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting bSetting;

    bSetting.blocks =  [task.defaults integerForKey:kSDTBlockLimitKey];
    bSetting.intertrialMS =  [task.defaults integerForKey:kSDTIntertrialMSKey];
    bSetting.intertrialJitterPC = [task.defaults integerForKey:kSDTIntertrialJitterPCKey];
    bSetting.acquireMS =  [task.defaults integerForKey:kSDTAcquireMSKey];
    bSetting.fixGraceMS = [task.defaults integerForKey:kSDTFixGraceMSKey];
    bSetting.fixateMS = [task.defaults integerForKey:kSDTFixateMSKey];
    bSetting.fixateJitterPC = [task.defaults integerForKey:kSDTFixJitterPCKey];
    bSetting.responseTimeMS = [task.defaults integerForKey:kSDTRespTimeMSKey];
    bSetting.tooFastMS = [task.defaults integerForKey:kSDTTooFastMSKey];
    bSetting.minSaccadeDurMS = [task.defaults integerForKey:kSDTSaccadeTimeMSKey];
    bSetting.postSaccadeDelayMS = [task.defaults integerForKey:kSDTPostSaccadeDelayMSKey];
    bSetting.breakPunishMS = [task.defaults integerForKey:kSDTBreakPunishMSKey];
    bSetting.leftRewardPC = [task.defaults integerForKey:kSDTLeftRewardPCKey];
    bSetting.fixWinWidthDeg = [task.defaults floatForKey:kSDTFixWindowWidthDegKey];
    bSetting.respWinWidthDeg = [task.defaults floatForKey:kSDTRespWindowWidthDegKey];
    bSetting.trialsToBonus = [task.defaults floatForKey:kSDTTrialsToBonusKey];
    bSetting.validRewardAdjustmentMS = [task.defaults floatForKey:kSDTValidRewardAdjustmentMSKey];
    bSetting.invalidRewardAdjustmentMS = [task.defaults floatForKey:kSDTInvalidRewardAdjustmentMSKey];
    bSetting.superBlockLimit = [task.defaults floatForKey:kSDTSuperBlockLimitKey];
    bSetting.superBlockLimitPC = [task.defaults floatForKey:kSDTSuperBlockLimitPCKey];
    return &bSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.sampleMS =  [task.defaults integerForKey:kSDTSampleMSKey];
    stimSetting.testMS =  [task.defaults integerForKey:kSDTTestMSKey];
    stimSetting.interstimMS =  [task.defaults integerForKey:kSDTInterstimMSKey];
    stimSetting.targetSpotDelayMS =  [task.defaults integerForKey:kSDTTargetSpotDelayMSKey];
    stimSetting.targetSpotDelayJitterPC=  [task.defaults integerForKey:kSDTTargetSpotDelayJitterPCKey];
    stimSetting.fixOffDelayMS =  [task.defaults integerForKey:kSDTFixOffDelayMSKey];
    stimSetting.fixOffDelayJitterPC=  [task.defaults integerForKey:kSDTFixOffDelayJitterPCKey];
    stimSetting.stimDurJitterPC =  [task.defaults integerForKey:kSDTStimJitterPCKey];
    stimSetting.interstimJitterPC = [task.defaults integerForKey:kSDTInterstimJitterPCKey];
    stimSetting.changeScale =  [task.defaults integerForKey:kSDTChangeScaleKey];
    stimSetting.orientationChanges =  [task.defaults integerForKey:kSDTOrientationChangesKey];
    stimSetting.maxChangeDeg =  [task.defaults floatForKey:kSDTMaxDirChangeDegKey];
    stimSetting.minChangeDeg =  [task.defaults floatForKey:kSDTMinDirChangeDegKey];
    stimSetting.wrongTargetAlpha =  [task.defaults floatForKey:kSDTWrongTargetAlphaKey];
    stimSetting.nonTargetCueAlpha =  [task.defaults floatForKey:kSDTNonTargetCueAlphaKey];
    stimSetting.targetCueAlpha =  [task.defaults floatForKey:kSDTTargetCueAlphaKey];
    
    return &stimSetting;
}

+ (PulseTrainData *)opticalTrainParameters:(float)amplitudeMW;
{
    static PulseTrainData data;

    data.pulseType = kMWPulses;
    data.amplitude = amplitudeMW;
    data.DAChannel = [task.defaults integerForKey:@"SDTLaserDAChannel"];
    data.doPulseMarkers = NO;       // deprecated
    data.doGate = [task.defaults boolForKey:@"SDTDoLaserGate"];
    data.durationMS = [task.defaults integerForKey:@"SDTPulseTrainDurMS"];
    data.frequencyHZ = [task.defaults floatForKey:@"SDTLaserFreqHz"];
//FIXME:    data.fullRangeV = kLLITC18DAVoltageRangeV
    data.gateBit = 0;               // deprecated;
    data.gatePorchMS = kMinGatePorchMS;
    data.pulseBiphasic = NO;
    data.pulseMarkerBit = 0;       // deprecated;
    data.pulseWidthUS = [task.defaults integerForKey:@"SDTLaserPulseWidthMS"] * 1000.0;
    data.UAPerV = 0;
    return &data;
}

+ (void)postFileEvents;
{
    long lValue;
    char *idString = "SignalDetection5 Version 1.0";
    
    [self reset];
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

    [task.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[SDTUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr)[SDTUtilities opticalTrainParameters:0]];
    [task.dataDoc putEvent:@"gabor0" withData:(Ptr)[[task.stimuli gaborAtLocation:0] gaborData]];
    [task.dataDoc putEvent:@"gabor1" withData:(Ptr)[[task.stimuli gaborAtLocation:1] gaborData]];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTRespTimeMSKey];
    [task.dataDoc putEvent:@"responseTimeMS" withData:&lValue];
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
    [task.digitalOut outputEventName:@"reset" withData:resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared;
    
    vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

+ (BOOL)inWindow:(LLEyeWindow *)window;
{
    BOOL inWindow = NO;
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:kSDTEyeToUseKey]) {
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

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    long index, changes, validNonmatchReps, invalidNonmatchReps, validStimNonmatchReps, invalidStimNonmatchReps;
    NSArray *changeArray;
    NSDictionary *entryDict = nil;
    enum AttendType attentionType = (enum AttendType)[task.defaults integerForKey:kSDTAttentionTypeKey];
    
    changes = [task.defaults integerForKey:kSDTOrientationChangesKey];
    IDBlockStatus.numOri = changes + 1;               // include no change as 0 degrees.
    IDBlockStatus.validInstructTrials = [task.defaults integerForKey:kSDTValidInstructTrialsKey];
    IDBlockStatus.invalidInstructTrials = [task.defaults integerForKey:kSDTInvalidInstructTrialsKey];
    IDBlockStatus.validDecoyTrials = [task.defaults integerForKey: kSDTValidDecoyTrialsKey];
    IDBlockStatus.invalidDecoyTrials = [task.defaults integerForKey: kSDTInvalidDecoyTrialsKey];
    IDBlockStatus.blockLimit = [task.defaults integerForKey:kSDTBlockLimitKey];
    
    // load orientationDeg.  We set index 0 to 0° always (a match) and 1 to numOri to the changes.

    changeArray = [task.defaults arrayForKey:kSDTChangeArrayKey];
    validNonmatchReps = invalidNonmatchReps = validStimNonmatchReps = invalidStimNonmatchReps = 0;
    for (index = 0; index < changes; index++) {
        entryDict = changeArray[index];
        IDBlockStatus.orientationsDeg[index + 1] = [[entryDict valueForKey:kSDTChangeKey] floatValue];
        if (attentionType == kSelect) {
            IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDTValidRepsKey] floatValue];
            IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDTValidStimRepsKey] floatValue];
            IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDTInvalidRepsKey] floatValue];
            IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDTInvalidStimRepsKey] floatValue];
        }
        else if (attentionType == kEffort) {
            if (attendLoc == 0) {
                IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDTValidRepsLEKey] floatValue];
                IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDTValidStimRepsLEKey] floatValue];
                IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDTInvalidRepsLEKey] floatValue];
                IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDTInvalidStimRepsLEKey] floatValue];
            }
            else if (attendLoc == 1) {
                IDBlockStatus.validReps[index + 1] = [[entryDict valueForKey:kSDTValidRepsHEKey] floatValue];
                IDBlockStatus.validStimReps[index + 1] = [[entryDict valueForKey:kSDTValidStimRepsHEKey] floatValue];
                IDBlockStatus.invalidReps[index + 1] = [[entryDict valueForKey:kSDTInvalidRepsHEKey] floatValue];
                IDBlockStatus.invalidStimReps[index + 1] = [[entryDict valueForKey:kSDTInvalidStimRepsHEKey] floatValue];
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
//    IDBlockStatus.repsPerSide = 4 * (IDBlockStatus.validReps[0] + IDBlockStatus.validStimReps[0] +
//                                    IDBlockStatus.invalidReps[0] + IDBlockStatus.invalidStimReps[0]);
    IDBlockStatus.repsPerSide = 2 * (IDBlockStatus.validReps[0] + IDBlockStatus.validStimReps[0] +
                                    IDBlockStatus.invalidReps[0] + IDBlockStatus.invalidStimReps[0]);
}

@end
