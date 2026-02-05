//
// MTDUtilities.m
// MTND
//
// Copyright 2023-2026 All rights reserved.
//

#import "MTDUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMathUtil.h>

#define kC50Squared 0.09
#define kDrivenRate 100.0
#define kSpontRate  5.0

// used in randUnitInterval()
#define kIA         16807
#define kIM         2147483647
#define kAM         (1.0 / kIM)
#define kIQ         127773
#define kIR         2836
#define kNTAB       32
#define kNDIV       (1 + (kIM - 1) / kNTAB)
#define kEPS        1.2e-7
#define kRNMX       (1.0 - kEPS)

@implementation MTDUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.blocks =  [task.defaults integerForKey:kMTDBlockLimitKey];
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [task.defaults integerForKey:kMTDFixateMSKey];
    behaviorSetting.fixateJitterPC = [task.defaults integerForKey:kMTDFixJitterPCKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [task.defaults integerForKey:kMTDSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [task.defaults integerForKey:kMTDErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [task.defaults floatForKey:kMTDFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [task.defaults floatForKey:kMTDRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (MapSetting *)getMapSetting;
{
    static MapSetting mapSetting;
    
    mapSetting.stimDurMS =  [task.defaults integerForKey:kMTDRFStimDurMSKey];
    mapSetting.interstimDurMS =  [task.defaults integerForKey:kMTDRFInterstimDurMSKey];
    mapSetting.numSteps = [task.defaults integerForKey:kMTDNumStepsKey];
    mapSetting.stepDirection =  [task.defaults integerForKey:kMTDTestDirectionKey];
    mapSetting.stepMultiplier = [task.defaults floatForKey:kMTDStepMultiplierKey];
    mapSetting.gaborSepSigma = [task.defaults floatForKey:kMTDGaborSepSigmaKey];
    mapSetting.azimuthDeg = [task.defaults floatForKey:kMTDRFAzimuthDegKey];
    mapSetting.elevationDeg =  [task.defaults floatForKey:kMTDRFElevationDegKey];
    mapSetting.directionDeg = [task.defaults floatForKey:kMTDPrefDirDegKey];
    mapSetting.gaborSigmaPerEcc = [task.defaults floatForKey:kMTDSigmaPerDegKey];
    mapSetting.gaborCyclesPerSigma = [task.defaults floatForKey:kMTDCyclesPerSigmaKey];
    return &mapSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.stimDurMS =  [task.defaults integerForKey:kMTDStimDurationMSKey];
    stimSetting.interstimDurMS =  [task.defaults integerForKey:kMTDInterstimMSKey];
    stimSetting.interStimJitterMS = [task.defaults integerForKey:kMTDInterstimJitterTauMSKey];
    stimSetting.stimDistribution =  [task.defaults integerForKey:kMTDStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [task.defaults integerForKey:kMTDPreStimMinMSKey];
    stimSetting.targetTauMS = [task.defaults integerForKey:kMTDTargetTauMSKey];
    stimSetting.maxTargetOnTimeMS = [task.defaults integerForKey:kMTDPreStimMaxMSKey];
    stimSetting.changeRemains =  [task.defaults boolForKey:kMTDChangeRemainKey];
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = task.q;

    guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:kMTDDirChangeDegKey];
    pQ->grain = 0.5;            // units in contrast percent (0.5%, or 0.005)
    pQ->initialSD = guessStim * 50; // initial SD of the threshold intensity guess
    time((time_t *)&pQ->seed);      // unpredictable seed for the random number generator
    srand((unsigned int)pQ->seed);
    
    pQ->nConds = 1;                 // one condition in this experiment
    pQ->nLevels = 500;              // number of possible testing intensities
    pQ->nTrials = 1000;             // limit on the number of trials per determination (not used?)
    pQ->nResponses = 2;             // two possible responses (hit or miss)
    pQ->quantileOrder = NAN;        // request that it be initialized by QuestOpen()
    pQ->fakeIt = NO;                // real data, not simulations by the quest routines
    pQ->function = WeibullPResponse; // we're fitting a Weibull function
    pQ->beta = kQuestBeta;          // slope for 2AFC psychometric function
    pQ->gamma = 0.05;               // guess at FA rate;
    pQ->delta = 0.10;               // guess at lapse rate
    pQ->epsilon = NAN;              // Request epsilon to be set automatically
    q_findIntensity(kQuestCriterion, pQ->function, 1, &pQ->epsilon, pQ->beta, pQ->gamma, pQ->delta, 0);
    for (condition = 0; condition < pQ->nConds; condition++) {
        pQ->guess[condition] = guessStim;
    }
}

+ (void)postFileEvents;
{
    long lValue;
    char *idString = "MTND Version 1.0";
    
    [MTDUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTDUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"mapSetting" withData:(Ptr)[MTDUtilities getMapSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTDUtilities getStimSetting]];

    lValue = [task.defaults integerForKey:kMTDStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTDInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTDPreStimMaxMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kMTDPreStimMinMSKey];
    [task.dataDoc putEvent:@"minTargetTimeMS" withData:(void *)&lValue];
    float fValue = task.stimController.frameRateHz;
    [task.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
}

// From Press et al 1992, Numerical Recipes in C, page 280.  Their function was float ran1(long *idum).
// Initialized and driven with (an initially negative) idum, it returns a value in the range [0-1] (exclusive).

+ (float)randUnitInterval:(long *)idum;
{
    int j;
    long k;
    static long iy = 0;
    static long iv[kNTAB];
    float temp;
    
    if (*idum <= 0 || !iy) {
        if (-(*idum) < 1) {
            *idum = 1;
        }
        else {
            *idum = -(*idum);
        }
        for (j = kNTAB + 7; j >= 0; j--) {
            k = (*idum) / kIQ;
            *idum = kIA * (*idum - k * kIQ) - kIR * k;
            if (*idum < 0) {
                *idum += kIM;
            }
            if (j < kNTAB) {
                iv[j] = *idum;
            }
        }
        iy = iv[0];
    }
    k = (*idum) / kIQ;
    *idum = kIA * (*idum - k * kIQ) - kIR * k;
    if (*idum < 0) {
        *idum += kIM;
    }
    j = (int)iy / kNDIV;
    iy = iv[j];
    iv[j] = *idum;
    temp = kAM * iy;
    if (temp > kRNMX) {
        return kRNMX;
    }
    else {
        return temp;
    }
}

+ (void)requestReset;
{
    if (task.mode == kTaskIdle) {
        [MTDUtilities reset];
    }
    else {
        task.resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronous call from endTrial to make sure  it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    Quest *pQ = task.q;
    QuestClose(pQ);
    [MTDUtilities initializeQuest];
    QuestOpen(pQ);
    
    [MTDUtilities updateBlockStatus];
    [task.stimuli reset];
    long resetType = 0;
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTDUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"mapSetting" withData:(Ptr)[MTDUtilities getMapSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTDUtilities getStimSetting]];
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
{
    long stimIndex;
    NSString *string;
    StimDesc stimDesc;
    
    [[stimList objectAtIndex:index] getValue:&stimDesc];
    string = @"";
    for (stimIndex = 0; stimIndex < kNumLocations; stimIndex++) {
        if (stimDesc.listType == kTargetStim) {
            if (stimIndex == trial.attendLoc) {
                string = [NSString stringWithFormat:@"T%@", string];
            }
            else  {
                string = [NSString stringWithFormat:@"%@X", string];
            }
        }
    }
    if ([string isEqualToString:@""]) {
        stimIndex = stimDesc.stimType;
        string = [NSString stringWithFormat:@"%2ld", stimIndex];
    }
    return string;
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    long numSteps = [task.defaults integerForKey:kMTDNumStepsKey];
    task.pBS->numOffsets = numSteps * 2 + 1;
    task.pBS->stimPerBlock = numSteps * 7 + 3;
    task.pBS->instructTrials = [task.defaults integerForKey:kMTDInstructionTrialsKey];
    task.pBS->blockLimit = [task.defaults integerForKey:kMTDBlockLimitKey];
    task.pBS->azimuthDeg[0] = [task.defaults floatForKey:kMTDRFAzimuthDegKey];
    task.pBS->elevationDeg[0] = [task.defaults floatForKey:kMTDRFElevationDegKey];
    task.pBS->prefDirDeg = [task.defaults floatForKey:kMTDPrefDirDegKey];
    task.pBS->nonPrefDirDeg = [task.defaults floatForKey:kMTDNonPrefDirDegKey];

    float eccDeg = sqrtf(task.pBS->azimuthDeg[0] * task.pBS->azimuthDeg[0] + task.pBS->elevationDeg[0] * task.pBS->elevationDeg[0]);
    float sigmaDeg = eccDeg * [task.defaults floatForKey:kMTDSigmaPerDegKey];
    float centerRad = atan2(task.pBS->azimuthDeg[0], task.pBS->elevationDeg[0]);
    float stepBaseDeg = [task.defaults floatForKey:kMTDGaborSepSigmaKey] * sigmaDeg;
    float multiplier = [task.defaults floatForKey:kMTDStepMultiplierKey];
    float dirSign = -1 + 2 * [task.defaults integerForKey:kMTDTestDirectionKey];  // CW or CCW testing (-1 or 1)
    task.pBS->offsetsDeg[0] = task.pBS->offsetsDeg[task.pBS->numOffsets - 1] = 0.0; // RF center stimulus & extreme
    do {
        if (task.pBS->offsetsDeg[task.pBS->numOffsets - 1] > 2 * eccDeg) {
            NSLog(@"MTDStimuli:setStimDescSpatialSettings: Step size is unattainably large. Reducing Gabor separation.");
            stepBaseDeg *= (2 * eccDeg) / task.pBS->offsetsDeg[task.pBS->numOffsets - 1];
            [task.defaults setFloat:stepBaseDeg / sigmaDeg forKey:kMTDGaborSepSigmaKey];
        }
        for (long step = 1; step <= numSteps; step++) {
            float stepDeg = stepBaseDeg * exp(log(multiplier) * (step - 1)) + fabs(task.pBS->offsetsDeg[step - 1]);
            float stepRad = -2.0 * asinf(stepDeg / (2.0 * eccDeg)) * dirSign;
            float testRad = centerRad + stepRad;
            float mapRad = centerRad - stepRad;
            task.pBS->offsetsDeg[step] = stepDeg * dirSign;
            task.pBS->azimuthDeg[step] = sin(testRad) * eccDeg;
            task.pBS->elevationDeg[step] = cos(testRad) * eccDeg;
            task.pBS->offsetsDeg[step + numSteps] = -stepDeg * dirSign;
            task.pBS->azimuthDeg[step + numSteps] = sin(mapRad) * eccDeg;
            task.pBS->elevationDeg[step + numSteps] = cos(mapRad) * eccDeg;
        }
    } while (task.pBS->offsetsDeg[task.pBS->numOffsets - 1] > 2 * eccDeg);
    [task.dataDoc putEvent:@"blockStatus" withData:task.pBS];
}

@end
