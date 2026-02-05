//
//  MTNUtilities.m
//  MTNAN
//
//  Created by Bram on 4/18/13.
//

#import "MTNUtilities.h"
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

@implementation MTNUtilities

+ (float)contrastForIndex:(long)contIndex;
{
    float contrast;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    switch (contIndex) {
        default:
        case 0:
            contrast = 0.0;
            break;
        case 1:
            contrast = [defaults floatForKey:kMTNLowContrastPCKey] / 100;
            break;
        case 2:
            contrast = [defaults floatForKey:kMTNHighContrastPCKey] / 100;
            break;
    }
    return contrast;
}

+ (float)directionDegForIndex:(long)dirIndex;
{
    float dirStepDeg = 360.0 / kNumDirections;
    return dirStepDeg * dirIndex;
}

+ (NSPoint)gaborAziEleDeg:(LocType)whichGabor;
{
    float aziDeg, eleDeg, rfRadians;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if (whichGabor == kTaskGabor) {
        aziDeg = [defaults floatForKey:kMTNTaskAzimuthDegKey];
        eleDeg = [defaults floatForKey:kMTNTaskElevationDegKey];
        rfRadians = atan2(aziDeg, eleDeg);
    }
    else {
        aziDeg = [defaults floatForKey:kMTNRFAzimuthDegKey];
        eleDeg = [defaults floatForKey:kMTNRFElevationDegKey];
        rfRadians = atan2(aziDeg, eleDeg);
        float gaborOffsetRad = [defaults floatForKey:kMTNGaborSepDegKey] / 2 * kRadiansPerDeg;
        rfRadians += ((whichGabor % 2) ? gaborOffsetRad : -gaborOffsetRad);
    }
    float eccDeg = sqrt(aziDeg * aziDeg + eleDeg * eleDeg);
    return NSMakePoint(sin(rfRadians) * eccDeg, cos(rfRadians) * eccDeg);
}

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    behaviorSetting.blocks =  [defaults integerForKey:kMTNBlockLimitKey];
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [defaults integerForKey:kMTNFixateMSKey];
    behaviorSetting.fixateJitterPC = [defaults integerForKey:kMTNFixJitterPCKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [defaults integerForKey:kMTNSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [defaults integerForKey:kMTNErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [defaults floatForKey:kMTNFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [defaults floatForKey:kMTNRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    stimSetting.stimDurationMS =  [defaults integerForKey:kMTNStimDurationMSKey];
    stimSetting.interStimMS =  [defaults integerForKey:kMTNInterstimMSKey];
    stimSetting.interStimJitterMS = [defaults integerForKey:kMTNInterstimJitterTauMSKey];
    stimSetting.stimDistribution =  [defaults integerForKey:kMTNStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [defaults integerForKey:kMTNMinPreStimMSKey];
    stimSetting.meanTargetOnTimeMS = [defaults integerForKey:kMTNMeanTargetMSKey];
    stimSetting.maxTargetOnTimeMS = [defaults integerForKey:kMTNMaxPreStimMSKey];
    stimSetting.changeRemains =  [defaults boolForKey:kMTNChangeRemainKey];
    stimSetting.gaborSepDeg = [defaults floatForKey:kMTNGaborSepDegKey];
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = task.q;

    guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:kMTNDirChangeDegKey];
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

+ (short)minStimDone:(short *)stimDone;
{
    short minStim = SHRT_MAX;
    for (long sIndex = 0; sIndex < kStimPerLocation; sIndex++) {
        minStim = MIN(minStim, stimDone[sIndex]);
    }
    return minStim;
}

+ (void)postFileEvents;
{
    long lValue;
    char *idString = "MTNAN Version 1.0";
    
    [MTNUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTNUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTNUtilities getStimSetting]];

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    lValue = [defaults integerForKey:kMTNStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [defaults integerForKey:kMTNInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [defaults integerForKey:kMTNMaxPreStimMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [defaults integerForKey:kMTNMinPreStimMSKey];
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
        [MTNUtilities reset];
    }
    else {
        resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronoous call from endTrial to make sure  it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    long c0, c1, d0, d1;
    Quest *pQ = task.q;
    QuestClose(pQ);
    [MTNUtilities initializeQuest];
    QuestOpen(pQ);
    
    [MTNUtilities updateBlockStatus];
    task.pBS->instructDone = task.pBS->blocksDone = 0;
    task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock;
    for (c0 = 0; c0 < kNumContrasts; c0++) {
        for (c1 = 0; c1 < kNumContrasts; c1++) {
            if (c0 == 0) {                                              // only one 0%/0% stimulus needed
                if (c1 == 0) {
                    for (d0 = 0; d0 < kNumDirections; d0++) {
                        for (d1 = 0; d1 < kNumDirections; d1++) {
                            stimDone[c0][c1][d0][d1] = (d0 == 0 && d1 == 0) ? 0 : SHRT_MAX;
                        }
                    }
                }
                else {                                                  // only one D1 per 0%/X%
                    for (d0 = 0; d0 < kNumDirections; d0++) {
                        for (d1 = 0; d1 < kNumDirections; d1++) {
                            stimDone[c0][c1][d0][d1] = (d0 == 0) ? 0 : SHRT_MAX;
                        }
                    }
                }
            }
            else if (c1 == 0) {                                         // only one D0 per X%/0%
                for (d0 = 0; d0 < kNumDirections; d0++) {
                    for (d1 = 0; d1 < kNumDirections; d1++) {
                        stimDone[c0][c1][d0][d1] = (d1 == 0) ? 0 : SHRT_MAX;
                    }
                }
            }
            else {
                for (d0 = 0; d0 < kNumDirections; d0++) {
                    for (d1 = 0; d1 < kNumDirections; d1++) {
                        stimDone[c0][c1][d0][d1] = 0;
                    }
                }
            }
        }
    }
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
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    task.pBS->instructTrials = [defaults integerForKey:kMTNInstructionTrialsKey];
    task.pBS->blockLimit = [defaults integerForKey:kMTNBlockLimitKey];
}

@end
