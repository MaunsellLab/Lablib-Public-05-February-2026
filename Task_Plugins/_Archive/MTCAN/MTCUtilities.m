//
//  MTCUtilities.m
//  MTCAN
//
//  Created by Bram on 4/18/13.
//

#import "MTCUtilities.h"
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

Quest questArray[kNumLocations];

@implementation MTCUtilities

+ (NSPoint)gaborAziEleDeg:(LocType)whichGabor;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    float aziDeg = [defaults floatForKey:kMTCRFAzimuthDegKey];
    float eleDeg = [defaults floatForKey:kMTCRFElevationDegKey];
    float gaborOffsetRad = [defaults floatForKey:kMTCGaborSepDegKey] / 2 * kRadiansPerDeg;
    float rfRadians = atan2(aziDeg, eleDeg);
    if (whichGabor == kGaborFar) {
        rfRadians += kPI;
    }
    else {
        rfRadians += ((whichGabor % 2) ? gaborOffsetRad : -gaborOffsetRad);
    }
    float eccDeg = sqrt(aziDeg * aziDeg + eleDeg * eleDeg);
    return NSMakePoint(sin(rfRadians) * eccDeg, cos(rfRadians) * eccDeg);
}

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    behaviorSetting.blocks =  [defaults integerForKey:kMTCBlockLimitKey];
    behaviorSetting.intertrialMS =  task.behaveMonitor.intertrialMS;
    behaviorSetting.acquireMS = task.behaveMonitor.acquireMS;
    behaviorSetting.fixGraceMS = task.behaveMonitor.settleMS;
    behaviorSetting.fixateMS = [defaults integerForKey:kMTCFixateMSKey];
    behaviorSetting.fixateJitterPC = [defaults integerForKey:kMTCFixJitterPCKey];
    behaviorSetting.responseTimeMS = task.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = task.behaveMonitor.tooFastMS;
    behaviorSetting.minSaccadeDurMS = [defaults integerForKey:kMTCSaccadeTimeMSKey];
    behaviorSetting.breakPunishMS = [defaults integerForKey:kMTCErrorTimeoutMSKey];
    behaviorSetting.rewardMS = task.behaveMonitor.rewardCompute.rewardBase;
    behaviorSetting.fixWinWidthDeg = [defaults floatForKey:kMTCFixWindowWidthDegKey];
    behaviorSetting.respWinWidthDeg = [defaults floatForKey:kMTCRespWindowWidthDegKey];
    return &behaviorSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    stimSetting.stimDurationMS =  [defaults integerForKey:kMTCStimDurationMSKey];
    stimSetting.interStimMS =  [defaults integerForKey:kMTCInterstimMSKey];
    stimSetting.interStimJitterMS = [defaults integerForKey:kMTCInterstimJitterTauMSKey];
    stimSetting.stimDistribution =  [defaults integerForKey:kMTCStimDistributionKey];
    stimSetting.minTargetOnTimeMS = [defaults integerForKey:kMTCMinPreStimMSKey];
    stimSetting.meanTargetOnTimeMS = [defaults integerForKey:kMTCMeanTargetMSKey];
    stimSetting.maxTargetOnTimeMS = [defaults integerForKey:kMTCMaxPreStimMSKey];
    stimSetting.changeRemains =  [defaults boolForKey:kMTCChangeRemainKey];
    stimSetting.gaborSepDeg = [defaults floatForKey:kMTCGaborSepDegKey];
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    NSString *keys[kNumLocations] = {kMTCDirChangeRF0DegKey, kMTCDirChangeRF1DegKey, kMTCDirChangeFarDegKey};
    static BOOL firstRun = YES;

    for (long locIndex = 0; locIndex < kNumLocations; locIndex++) {
        Quest *pQ = &questArray[locIndex];
        if (!firstRun) {                // need to close any previously opened versions
            QuestClose(pQ);
        }
        guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:keys[locIndex]];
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
    //    pQ->gamma = [defaults floatForKey:kSTCFARatePCKey] / 100.0;    // lower asymptote
    //    pQ->delta = [defaults floatForKey:kSTCLapseRatePCKey] / 100.0; // lapse rate
        pQ->gamma = 0.05;               // guess at FA rate;
        pQ->delta = 0.10;               // guess at lapse rate
        pQ->epsilon = NAN;              // Request epsilon to be set automatically
        q_findIntensity(kQuestCriterion, pQ->function, 1, &pQ->epsilon, pQ->beta, pQ->gamma, pQ->delta, 0);
        for (condition = 0; condition < pQ->nConds; condition++) {
            pQ->guess[condition] = guessStim;
        }
        QuestOpen(pQ);
    }
    if (firstRun) {
        task.q = questArray;
        firstRun = NO;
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
    char *idString = "MTCAN Version 1.0";
    
    [MTCUtilities reset];
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[MTCUtilities getBehaviorSetting]];
    [task.dataDoc putEvent:@"stimSetting" withData:(Ptr)[MTCUtilities getStimSetting]];

    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    lValue = [defaults integerForKey:kMTCStimDurationMSKey];
    [task.dataDoc putEvent:@"stimDurationMS" withData:&lValue];
    lValue = [defaults integerForKey:kMTCInterstimMSKey];
    [task.dataDoc putEvent:@"interstimMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [defaults integerForKey:kMTCMaxPreStimMSKey];
    [task.dataDoc putEvent:@"maxTargetTimeMS" withData:(void *)&lValue];
    lValue = [defaults integerForKey:kMTCMinPreStimMSKey];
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
        [MTCUtilities reset];
    }
    else {
        resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronoous call from endTrial to make sure  it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    [MTCUtilities initializeQuest];
    [MTCUtilities updateBlockStatus];
    task.pBS->instructDone = task.pBS->locationsDone = task.pBS->blocksDone = 0;
    for (long lIndex = 0; lIndex < kNumLocations; lIndex++) {
        for (long sIndex = 0; sIndex < kStimPerLocation; sIndex++) {
            task.pBS->stimDone[lIndex][sIndex] = 0;
        }
    }
    task.pBS->attendLoc = rand() % kNumLocations;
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
        if (stimDesc.listTypes[stimIndex] == kTargetStim) {
            if (stimIndex == trial.attendLoc) {
                string = [NSString stringWithFormat:@"T%@", string];
            }
            else  {
                string = [NSString stringWithFormat:@"%@X", string];
            }
        }
    }
    if ([string isEqualToString:@""]) {
        stimIndex = stimDesc.stimTypes[kGabor0] * kRFStimTypes + stimDesc.stimTypes[kGabor1];
        string = [NSString stringWithFormat:@"%2ld", stimIndex];
    }
    return string;
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure.

+ (void)updateBlockStatus;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    task.pBS->instructTrials = [defaults integerForKey:kMTCInstructionTrialsKey];
    task.pBS->blockLimit = [defaults integerForKey:kMTCBlockLimitKey];
    task.pBS->stimPerLocation = [defaults integerForKey:kMTCStimPerLocationKey];
}

@end
