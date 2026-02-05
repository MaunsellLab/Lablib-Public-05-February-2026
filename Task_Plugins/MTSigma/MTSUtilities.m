//
// MTSUtilities.m
// MTSigma
//
// Copyright 2023-2026 All rights reserved.
//

#import "MTSUtilities.h"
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

@implementation MTSUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.blocks =  [task.defaults integerForKey:kMTSBlockLimitKey];
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [task.defaults integerForKey:kMTSFixateMSKey];
    behaviorSetting.fixateJitterPC = [task.defaults integerForKey:kMTSFixJitterPCKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [task.defaults integerForKey:kMTSSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [task.defaults integerForKey:kMTSErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [task.defaults floatForKey:kMTSFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [task.defaults floatForKey:kMTSRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (MapSetting *)getMapSetting;
{
    static MapSetting mapSetting;
    
    mapSetting.stimDurMS =  [task.defaults integerForKey:kMTSRFStimDurMSKey];
    mapSetting.interstimDurMS =  [task.defaults integerForKey:kMTSRFInterstimDurMSKey];
    mapSetting.numSteps = [task.defaults integerForKey:kMTSNumContrastsKey];
    mapSetting.azimuthDeg[kRFCenterLoc] = [task.defaults floatForKey:kMTSRFCentAziDegKey];
    mapSetting.azimuthDeg[kRFPeriphLoc] = [task.defaults floatForKey:kMTSRFPeriphAziDegKey];
    mapSetting.elevationDeg[kRFCenterLoc] =  [task.defaults floatForKey:kMTSRFCentEleDegKey];
    mapSetting.elevationDeg[kRFPeriphLoc] =  [task.defaults floatForKey:kMTSRFPeriphEleDegKey];
    mapSetting.directionDeg[kPrefDir] = [task.defaults floatForKey:kMTSPrefDirDegKey];
    mapSetting.directionDeg[kNonPrefDir] = [task.defaults floatForKey:kMTSNonPrefDirDegKey];
    mapSetting.gaborSigmaPerEcc = [task.defaults floatForKey:kMTSSigmaPerDegKey];
    mapSetting.gaborCyclesPerSigma = [task.defaults floatForKey:kMTSCyclesPerSigmaKey];
    return &mapSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.stimDurMS =  [task.defaults integerForKey:kMTSStimDurationMSKey];
    stimSetting.interstimDurMS =  [task.defaults integerForKey:kMTSInterstimMSKey];
    stimSetting.interStimJitterMS = [task.defaults integerForKey:kMTSInterstimJitterTauMSKey];
    stimSetting.stimDistribution =  [task.defaults integerForKey:kMTSStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [task.defaults integerForKey:kMTSPreStimMinMSKey];
    stimSetting.meanTargetOnTimeMS = [task.defaults integerForKey:kMTSMeanTargetMSKey];
    stimSetting.maxTargetOnTimeMS = [task.defaults integerForKey:kMTSPreStimMaxMSKey];
    stimSetting.changeRemains =  [task.defaults boolForKey:kMTSChangeRemainKey];
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = task.q;

    guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:kMTSDirChangeDegKey];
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
    char *idString = "MTSigma Version 1.0";
    
    [MTSUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTSUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"mapSetting" withData:(Ptr)[MTSUtilities getMapSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTSUtilities getStimSetting]];

    lValue = [task.defaults integerForKey:kMTSStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTSInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTSPreStimMaxMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kMTSPreStimMinMSKey];
    [task.dataDoc putEvent:@"minTargetTimeMS" withData:(void *)&lValue];
    float fValue = task.stimController.frameRateHz;
    [task.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
}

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
        [MTSUtilities reset];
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
    [MTSUtilities initializeQuest];
    QuestOpen(pQ);
    
    [MTSUtilities updateBlockStatus];
    [task.stimuli reset];
    long resetType = 0;
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTSUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"mapSetting" withData:(Ptr)[MTSUtilities getMapSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTSUtilities getStimSetting]];
    [task.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (NSString *)stringForStimDescEntry:(NSArray *)stimList entryIndex:(long)index trialDesc:(TrialDesc)trial;
{
    long stimIndex;
    NSString *string;
    StimDesc stimDesc;
    
    [[stimList objectAtIndex:index] getValue:&stimDesc];
    string = @"";
    for (stimIndex = 0; stimIndex < kNumRFLoc; stimIndex++) {
        if (stimDesc.stimType == kTargetStim) {
            string = [NSString stringWithFormat:@"T%@", string];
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
    task.pBS->numContrasts = [task.defaults integerForKey:kMTSNumContrastsKey];
    for (long c = 0; c < task.pBS->numContrasts; c++) {
        double log2 = log(2.0);
        task.pBS->contrasts[c] = exp(-log2 * (task.pBS->numContrasts - 1 - c));
    }
    task.pBS->stimPerBlock = task.pBS->numContrasts * kNumRFLoc * kNumRFDir;
    task.pBS->instructTrials = [task.defaults integerForKey:kMTSInstructionTrialsKey];
    task.pBS->blockLimit = [task.defaults integerForKey:kMTSBlockLimitKey];
    task.pBS->azimuthDeg[kRFCenterLoc] = [task.defaults floatForKey:kMTSRFCentAziDegKey];
    task.pBS->elevationDeg[kRFCenterLoc] = [task.defaults floatForKey:kMTSRFCentEleDegKey];
    task.pBS->azimuthDeg[kRFPeriphLoc] = [task.defaults floatForKey:kMTSRFPeriphAziDegKey];
    task.pBS->elevationDeg[kRFPeriphLoc] = [task.defaults floatForKey:kMTSRFPeriphEleDegKey];
    task.pBS->dirDeg[kPrefDir] = [task.defaults floatForKey:kMTSPrefDirDegKey];
    task.pBS->dirDeg[kNonPrefDir] = [task.defaults floatForKey:kMTSNonPrefDirDegKey];
    [task.dataDoc putEvent:@"blockStatus" withData:task.pBS];
}

@end
