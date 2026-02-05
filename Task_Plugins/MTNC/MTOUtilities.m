//
// MTOUtilities.m
// MTNC
//
// Copyright 2013-2026 All rights reserved.
//

#import "MTOUtilities.h"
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

@implementation MTOUtilities

+ (float)directionDegForIndex:(long)dirIndex;
{
    float dirStepDeg = 360.0 / kNumDirections;
    return dirStepDeg * dirIndex;
}

+ (NSPoint)gaborAziEleDeg:(LocType)whichGabor;
{
    float aziDeg, eleDeg, rfRadians;
    if (whichGabor == kTaskGabor) {
        aziDeg = [task.defaults floatForKey:kMTOTaskAzimuthDegKey];
        eleDeg = [task.defaults floatForKey:kMTOTaskElevationDegKey];
        rfRadians = atan2(aziDeg, eleDeg);
    }
    else {
        aziDeg = [task.defaults floatForKey:kMTORFAzimuthDegKey];
        eleDeg = [task.defaults floatForKey:kMTORFElevationDegKey];
        rfRadians = atan2(aziDeg, eleDeg);
        float gaborOffsetRad = [task.defaults floatForKey:kMTOGaborSepDegKey] / 2 * kRadiansPerDeg;
        rfRadians += ((whichGabor % 2) ? gaborOffsetRad : -gaborOffsetRad);
    }
    float eccDeg = sqrt(aziDeg * aziDeg + eleDeg * eleDeg);
    return NSMakePoint(sin(rfRadians) * eccDeg, cos(rfRadians) * eccDeg);
}

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    behaviorSetting.blocks =  [task.defaults integerForKey:kMTOBlockLimitKey];
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [task.defaults integerForKey:kMTOFixateMSKey];
    behaviorSetting.fixateJitterPC = [task.defaults integerForKey:kMTOFixJitterPCKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [task.defaults integerForKey:kMTOSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [task.defaults integerForKey:kMTOErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [task.defaults floatForKey:kMTOFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [task.defaults floatForKey:kMTORespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    stimSetting.stimDurationMS =  [task.defaults integerForKey:kMTOStimDurationMSKey];
    stimSetting.interStimMS =  [task.defaults integerForKey:kMTOInterstimMSKey];
    stimSetting.interStimJitterMS = [task.defaults integerForKey:kMTOInterstimJitterTauMSKey];
    stimSetting.stimDistribution =  [task.defaults integerForKey:kMTOStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [task.defaults integerForKey:kMTOPreStimMinMSKey];
    stimSetting.targetTauMS = [task.defaults integerForKey:kMTOTargetTauMSKey];
    stimSetting.maxTargetOnTimeMS = [task.defaults integerForKey:kMTOPreStimMaxMSKey];
    stimSetting.changeRemains =  [task.defaults boolForKey:kMTOChangeRemainKey];
    stimSetting.gaborSepDeg = [task.defaults floatForKey:kMTOGaborSepDegKey];
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = task.q;

    guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:kMTODirChangeDegKey];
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
    char *idString = "MTNC Version 1.0";
    
    [MTOUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTOUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTOUtilities getStimSetting]];

    lValue = [task.defaults integerForKey:kMTOStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTOInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [task.defaults integerForKey:kMTOPreStimMaxMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [task.defaults integerForKey:kMTOPreStimMinMSKey];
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
        [MTOUtilities reset];
    }
    else {
        resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronous call from endTrial to make sure  it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    Quest *pQ = task.q;
    QuestClose(pQ);
    [MTOUtilities initializeQuest];
    QuestOpen(pQ);
    
    [MTOUtilities updateBlockStatus];
    task.pBS->instructDone = task.pBS->blocksDone = 0;
    task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock;
    [task.diagnosticsController reset];
    [task.stimuli shuffleStimSequence];
    long resetType = 0;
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
    task.pBS->stimPerBlock = kStimPerBlock;
    task.pBS->instructTrials = [task.defaults integerForKey:kMTOInstructionTrialsKey];
    task.pBS->blockLimit = [task.defaults integerForKey:kMTOBlockLimitKey];
}

@end
