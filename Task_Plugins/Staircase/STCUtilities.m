//
// STCUtilities.m
//
// Copyright 2017-2026 All rights reserved.
//

#import "STC.h"
#import "STCUtilities.h"

#define kC50Squared            0.09
#define kDrivenRate            100.0
#define kSpontRate            5.0

@implementation STCUtilities

+ (BOOL)floatValueChanged:(float)newValue oldValue:(float *)pFloat;
{
    float oldValue = *pFloat;

    *pFloat = newValue;
    return (oldValue != *pFloat);
}

// Set up the necessary fields in the QUEST structure and load the associated parameters

+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = task.q;
    long stimType = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCStimTypeKey];

    if (stimType == kGaborType) {
        guessStim = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCContrastGuessKey];
        pQ->grain = 0.5;            // units in contrast percent (0.5%, or 0.005)
    }
    else {
        guessStim = MIN([[NSUserDefaults standardUserDefaults] floatForKey:kSTCPowerGuessKey],
                        [task.dataController maxMWForChannel:0]);
        pQ->grain = 0.025;            // units in contrast percent (0.5%, or 0.005)
    }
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
    pQ->gamma = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCFARatePCKey] / 100.0;    // lower asymptote
    pQ->delta = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCLapseRatePCKey] / 100.0; // lapse rate
    pQ->epsilon = NAN;              // Request epsilon to be set automatically
    q_findIntensity(kQuestCriterion, pQ->function, 1, &pQ->epsilon, pQ->beta, pQ->gamma, pQ->delta, 0);
    for (condition = 0; condition < pQ->nConds; condition++) {
        pQ->guess[condition] = guessStim;
    }
}

+ (BOOL)longValueChanged:(long)newValue oldValue:(long *)pLong;
{
    long oldValue = *pLong;

    *pLong = newValue;
    return (oldValue != *pLong);
}

// Version 1: Included version string, corrected error where voltages rather than powers were posted.
// Version 1.1: Added opto contrast setting to trialDesc
// Version 2.0: Fixed bug on RTs for in LLBehavMonitor

+ (void)postFileEvents;
{
    long lValue;
    float version = 2.0;
    char *idString = "Staircase Version 2.0";
    
    [task.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [task.dataDoc putEvent:@"version" withData:&version];
    [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    lValue = [task.defaults integerForKey:kLLSubjectNumberKey];
    [task.dataDoc putEvent:@"subjectNumber" withData:&lValue];
    lValue = task.dataController.usingSyntheticDevice;
    [task.dataDoc putEvent:@"syntheticData" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kSTCPreStimMaxMSKey];
    [task.dataDoc putEvent:@"preStimMaxMS" withData:&lValue];
    lValue =  [[NSUserDefaults standardUserDefaults] integerForKey:kSTCPreStimMinMSKey];
    [task.dataDoc putEvent:@"preStimMinMS" withData:&lValue];
    lValue = task.behaveMonitor.intertrialMS;
    [task.dataDoc putEvent:@"intertrialMS" withData:&lValue];
    lValue = task.behaveMonitor.intertrialJitterPC;
    [task.dataDoc putEvent:@"intertrialJitterPC" withData:&lValue];
    lValue = task.behaveMonitor.acquireMS;
    [task.dataDoc putEvent:@"acquireMS" withData:&lValue];
    lValue = task.behaveMonitor.reactMS;
    [task.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = task.behaveMonitor.tooFastMS;
    [task.dataDoc putEvent:@"tooFastMS" withData:&lValue];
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

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into the blockStatus structure. If the values have changed, reset the counters.  Update the counters to reflect how
// many trials have been completed.

+ (void)updateBlockStatus;
{
    BOOL mustReset = NO;

    // We need to map the pop-up menu indices to our stimulus constants because the two menus have different entries

    mustReset |= [self longValueChanged:[[NSUserDefaults standardUserDefaults] integerForKey:kSTCStimTypeKey]
                                   oldValue:(long *)&blockStatus.stimType];
    blockStatus.visualDurMS  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCVisualDurMSKey];
    blockStatus.minContrastPC  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCMinContrastPCKey];
    blockStatus.maxContrastPC  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCMaxContrastPCKey];
    blockStatus.optoDurMS  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCOptiDurMSKey];
    blockStatus.optoDelayMS  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCOptiDelayMSKey];
    blockStatus.minPowerMW  = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCMinPowerMWKey];
    blockStatus.maxPowerMW  = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCMaxPowerMWKey];
    blockStatus.quenchDurMS  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCQuenchDurMSKey];
    blockStatus.quenchDelayMS  = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCQuenchDelayMSKey];
    blockStatus.quenchPowerMW  = [[NSUserDefaults standardUserDefaults] floatForKey:kSTCQuenchPowerMWKey];
    if (mustReset) {
        [task.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
        [self reset];
    }
}

@end
