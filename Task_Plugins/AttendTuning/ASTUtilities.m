//
// UtilityFunctions.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "AST.h"
#import "ASTUtilities.h"
#import "AttendTuning.h"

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

@implementation ASTUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting bSetting;

    bSetting.blocks =  [task.defaults integerForKey:kASTBlockLimitKey];
    bSetting.intertrialMS =  [task.defaults integerForKey:ASTIntertrialMSKey];
    bSetting.intertrialJitterPC = [task.defaults integerForKey:ASTIntertrialJitterPCKey];
    bSetting.acquireMS =  [task.defaults integerForKey:ASTAcquireMSKey];
    bSetting.fixGraceMS = [task.defaults integerForKey:ASTFixGraceMSKey];
    bSetting.fixateMS = [task.defaults integerForKey:kASTFixateMSKey];
    bSetting.fixateJitterPC = [task.defaults integerForKey:kASTFixJitterPCKey];
    bSetting.responseTimeMS = [task.defaults integerForKey:kASTRespTimeMSKey];
    bSetting.tooFastMS = [task.defaults integerForKey:ASTTooFastMSKey];
    bSetting.minSaccadeDurMS = [task.defaults integerForKey:ASTSaccadeTimeMSKey];
    bSetting.postSaccadeDelayMS = [task.defaults integerForKey:ASTPostSaccadeDelayMSKey];
    bSetting.breakPunishMS = [task.defaults integerForKey:ASTBreakPunishMSKey];
    bSetting.leftRewardPC = [task.defaults integerForKey:ASTLeftRewardPCKey];
    bSetting.fixWinWidthDeg = [task.defaults floatForKey:ASTFixWindowWidthDegKey];
    bSetting.respWinWidthDeg = [task.defaults floatForKey:ASTRespWindowWidthDegKey];
    bSetting.trialsToBonus = [task.defaults floatForKey:ASTTrialsToBonusKey];
    bSetting.validRewardAdjustmentMS = [task.defaults floatForKey:ASTValidRewardAdjustmentMSKey];
    bSetting.invalidRewardAdjustmentMS = [task.defaults floatForKey: ASTInvalidRewardAdjustmentMSKey];
    return &bSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.sampleMS =  [task.defaults integerForKey:kASTSampleMSKey];
    stimSetting.testMS =  [task.defaults integerForKey:kASTTestMSKey];
    stimSetting.interstimMS =  [task.defaults integerForKey:kASTInterstimMSKey];
    stimSetting.targetSpotDelayMS =  [task.defaults integerForKey:kASTTargetSpotDelayMSKey];
    stimSetting.targetSpotDelayJitterPC=  [task.defaults integerForKey:kASTTargetSpotDelayJitterPCKey];
    stimSetting.fixOffDelayMS =  [task.defaults integerForKey:kASTFixOffDelayMSKey];
    stimSetting.fixOffDelayJitterPC=  [task.defaults integerForKey:kASTFixOffDelayJitterPCKey];
    stimSetting.stimDurJitterPC =  [task.defaults integerForKey:kASTStimJitterPCKey];
    stimSetting.interstimJitterPC = [task.defaults integerForKey:kASTInterstimJitterPCKey];
    stimSetting.changeScale =  [task.defaults integerForKey:kASTChangeScaleKey];
    stimSetting.orientationChanges =  [task.defaults integerForKey:kASTOrientationChangesKey];
    stimSetting.maxChangeDeg =  [task.defaults floatForKey:kASTMaxDirChangeDegKey];
    stimSetting.minChangeDeg =  [task.defaults floatForKey:kASTMinDirChangeDegKey];
    stimSetting.wrongTargetAlpha =  [task.defaults floatForKey:kASTWrongTargetAlphaKey];
    stimSetting.nonTargetCueAlpha =  [task.defaults floatForKey:kASTNonTargetCueAlphaKey];
    stimSetting.targetCueAlpha =  [task.defaults floatForKey:kASTTargetCueAlphaKey];
    
    return &stimSetting;
}

+ (PulseTrainData *)opticalTrainParameters:(float)amplitudeMW;
{
    static PulseTrainData data;

    data.pulseType = kMWPulses;
    data.amplitude = amplitudeMW;
    data.DAChannel = [task.defaults integerForKey:@"ASTLaserDAChannel"];
    data.doPulseMarkers = NO;       // deprecated
    data.doGate = [task.defaults boolForKey:@"ASTDoLaserGate"];
    data.durationMS = [task.defaults integerForKey:@"ASTPulseTrainDurMS"];
    data.frequencyHZ = [task.defaults floatForKey:@"ASTLaserFreqHz"];
//FIXME:    data.fullRangeV = kLLITC18DAVoltageRangeV
    data.gateBit = 0;               // deprecated;
    data.gatePorchMS = kMinGatePorchMS;
    data.pulseBiphasic = NO;
    data.pulseMarkerBit = 0;       // deprecated;
    data.pulseWidthUS = [task.defaults integerForKey:@"ASTLaserPulseWidthMS"] * 1000.0;
    data.UAPerV = 0;
    return &data;
}

+ (void)postFileEvents;
{
    long lValue;
    char *idString = "AttendTuning Version 1.0";
    
    [self reset];
     [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];

    [task.dataDoc putEvent:@"blockStatus" withData:task.pBS];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[ASTUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[ASTUtilities getStimSetting]];
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr)[ASTUtilities opticalTrainParameters:0]];
    [task.dataDoc putEvent:@"gabor0" withData:(Ptr)[[task.stimuli gaborAtLocation:0] gaborData]];
    [task.dataDoc putEvent:@"gabor1" withData:(Ptr)[[task.stimuli gaborAtLocation:1] gaborData]];
    lValue = [[NSUserDefaults standardUserDefaults] integerForKey:kASTRespTimeMSKey];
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
    
    switch ([[NSUserDefaults standardUserDefaults] integerForKey:ASTEyeToUseKey]) {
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
    task.pBS->blockLimit = [task.defaults integerForKey:kASTBlockLimitKey];
    task.pBS->validInstructTrials = [task.defaults integerForKey:kASTValidInstructTrialsKey];
    task.pBS->invalidInstructTrials = [task.defaults integerForKey:kASTInvalidInstructTrialsKey];
    task.pBS->validDecoyTrials = [task.defaults integerForKey: kASTValidDecoyTrialsKey];
    task.pBS->invalidDecoyTrials = [task.defaults integerForKey: kASTInvalidDecoyTrialsKey];

    task.pBS->numSeparations = [task.defaults integerForKey:kASTNumSeparationsKey];
    NSArray *sepArray = [task.defaults arrayForKey:kASTSeparationArrayKey];
    for (long index = 0; index < task.pBS->numSeparations; index++) {
        NSDictionary *entryDict = sepArray[index];
        task.pBS->separationsDeg[index] = [[entryDict valueForKey:kASTSepDegKey] floatValue];
    }

    // load orientationDeg.  We set index 0 to 0° always (a match) and 1-numOri to the changes.
    long validNonmatchReps, invalidNonmatchReps, validStimNonmatchReps, invalidStimNonmatchReps;
    validNonmatchReps = invalidNonmatchReps = validStimNonmatchReps = invalidStimNonmatchReps = 0;
    long changes = [task.defaults integerForKey:kASTOrientationChangesKey];
    NSArray *changeArray = [task.defaults arrayForKey:kASTChangeArrayKey];
    task.pBS->numOri = changes + 1;               // include no change as 0 degrees.
    for (long index = 0; index < changes; index++) {
        NSDictionary *entryDict = changeArray[index];
        task.pBS->orientationsDeg[index + 1] = [[entryDict valueForKey:kASTChangeKey] floatValue];
        task.pBS->validReps[index + 1] = [[entryDict valueForKey:kASTValidRepsKey] floatValue];
        task.pBS->validStimReps[index + 1] = [[entryDict valueForKey:kASTValidStimRepsKey] floatValue];
        task.pBS->invalidReps[index + 1] = [[entryDict valueForKey:kASTInvalidRepsKey] floatValue];
        task.pBS->invalidStimReps[index + 1] = [[entryDict valueForKey:kASTInvalidStimRepsKey] floatValue];
        validNonmatchReps += task.pBS->validReps[index + 1];
        validStimNonmatchReps += task.pBS->validStimReps[index + 1];
        invalidNonmatchReps += task.pBS->invalidReps[index + 1];
        invalidStimNonmatchReps += task.pBS->invalidStimReps[index + 1];
    }

    task.pBS->numSideReps = [task.defaults integerForKey:kASTRepsPerSideKey];

    // The 0 index corresponds to the match trials (0° orientation change)
    task.pBS->orientationsDeg[0] = 0.0;
    task.pBS->validReps[0] = validNonmatchReps;                   // make number matches == number non-matches
    task.pBS->validStimReps[0] = validStimNonmatchReps;           // make number matches == number non-matches
    task.pBS->invalidReps[0] = invalidNonmatchReps;               // make number matches == number non-matches
    task.pBS->invalidStimReps[0] = invalidStimNonmatchReps;       // make number matches == number non-matches
    task.pBS->numTrials = 2 * (task.pBS->validReps[0] + task.pBS->validStimReps[0] +
                task.pBS->invalidReps[0] + task.pBS->invalidStimReps[0]); // Non-match + equal number match
}

@end
