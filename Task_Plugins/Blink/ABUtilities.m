//
// ABUtilities.m
// Blink
//
// Copyright 2023-2026 All rights reserved.
//

#import "ABUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMathUtil.h>

#define kDelayRepsKey   @"delayReps"
#define kDelayStimKey   @"delayStim"
#define kC50Squared     0.09
#define kDrivenRate     100.0
#define kSpontRate      5.0

NSLock *updateLock = nil;

@implementation ABUtilities

+ (BehaviorSetting *)getBehaviorSetting;
{
    static BehaviorSetting behaviorSetting;

    behaviorSetting.responseTimeMS = abTask.behaveMonitor.reactMS;
    behaviorSetting.tooFastMS = abTask.behaveMonitor.tooFastMS;
    behaviorSetting.rewardMS = abTask.behaveMonitor.rewardCompute.rewardBase;
    return &behaviorSetting;
}

+ (StimSetting *)getStimSetting;
{
    static StimSetting stimSetting;

    stimSetting.stimDurFrames =  [abTask.defaults integerForKey:kABStimDurFramesKey];
    stimSetting.interstimDurFrames =  [abTask.defaults integerForKey:kABInterstimDurFramesKey];
    stimSetting.stimDistribution =  [abTask.defaults integerForKey:kABStimDistributionKey];
    stimSetting.minTargetOnTimeS = [abTask.defaults integerForKey:kABMinPreStimSKey];
    stimSetting.targetTauS = [abTask.defaults integerForKey:kABTargetTauSKey];
    stimSetting.maxTargetOnTimeS = [abTask.defaults integerForKey:kABMaxPreStimSKey];
    stimSetting.frameRateHz = abTask.stimController.frameRateHz;
    return &stimSetting;
}

// Set up the necessary fields in the QUEST structure and load the associated parameters
+ (void)initializeQuest;
{
    long condition;
    float guessStim;
    Quest *pQ = abTask.q;

    guessStim = 123;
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
    char *idString = "Blink Version 1.0";

    [abTask.dataDoc putEvent:@"text" withData:idString lengthBytes:strlen(idString)];
    [abTask.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[ABUtilities getBehaviorSetting]];
    [abTask.dataDoc putEvent:@"stimSetting" withData:(Ptr)[ABUtilities getStimSetting]];

    lValue = [abTask.defaults integerForKey:kABStimDurFramesKey];
    [abTask.dataDoc putEvent:@"stimDurFrames" withData:&lValue];
    lValue = [abTask.defaults integerForKey:kABInterstimDurFramesKey];
    [abTask.dataDoc putEvent:@"interstimDurFrames" withData:&lValue];
    lValue = abTask.behaveMonitor.reactMS;
    [abTask.dataDoc putEvent:@"reactMS" withData:&lValue];
    lValue = [abTask.defaults floatForKey:kABMaxPreStimSKey];
    [abTask.dataDoc putEvent:@"maxTargetTimeS" withData:(void *)&lValue];
    lValue = [abTask.defaults floatForKey:kABMinPreStimSKey];
    [abTask.dataDoc putEvent:@"minTargetTimeS" withData:(void *)&lValue];
    float fValue = abTask.stimController.frameRateHz;
    [abTask.dataDoc putEvent:@"frameRateHz" withData:(void *)&fValue];
}

+ (void)requestReset;
{
    if (abTask.mode == kTaskIdle) {
        [self reset];
    }
    else {
        abTask.resetFlag = YES;
    }
}

// Reset all task counters.  This is done as a synchronous call from endTrial to make sure  it aligns with trial
// selection in intertrial.
+ (void)reset;
{
    Quest *pQ = abTask.q;
    QuestClose(pQ);
    [ABUtilities initializeQuest];
    QuestOpen(pQ);

    [ABUtilities updateBlockStatus];
    BlockStatus *pBS = abTask.pBS;
    pBS->numDoneThisBlock = pBS->numDoneFutureBlocks = pBS->blocksDone = 0;
    // We use -1 to forbid delay trials on the singletons and no-delay trials on the pairs
    for (long tIndex = 0; tIndex < kNumTrialTypes; tIndex++) {
        pBS->repsDone[tIndex][0] = (tIndex <= kLeftTrial) ? 0 : -1;
        for (long dIndex = 1; dIndex < kMaxDelays; dIndex++) {
            pBS->repsDone[tIndex][dIndex] = (tIndex <= kLeftTrial || pBS->numRepsEachDelay[dIndex] < 1) ? -1 : 0;
        }
    }
    [abTask.stimuli reset];
    long resetType = 0;
    [abTask.dataDoc putEvent:@"behaviorSetting" withData:(Ptr)[ABUtilities getBehaviorSetting]];
    [abTask.dataDoc putEvent:@"stimSetting" withData:(Ptr)[ABUtilities getStimSetting]];
    char targetChar = abTask.stimuli.rightRespTargetChar;
    [abTask.dataDoc putEvent:@"rightTargetChar" withData:&targetChar];
    targetChar = abTask.stimuli.leftRespTargetChar;
    [abTask.dataDoc putEvent:@"leftTargetChar" withData:&targetChar];
    [abTask.dataDoc putEvent:@"reset" withData:&resetType];
}

+ (float)spikeRateFromStimValue:(float)normalizedValue;
{
    double vSquared = normalizedValue * normalizedValue;
    return kDrivenRate *  vSquared / (vSquared + kC50Squared) + kSpontRate;
}

+ (void)dumpArray:(NSArray *)array;
{
    if (array == nil) {
        array = [NSMutableArray arrayWithArray:[abTask.defaults arrayForKey:kABDelayArrayKey]];
    }
    for (long c = 0; c < array.count; c++) {
        NSDictionary *entryDict = array[c];
        long value = [entryDict[kDelayStimKey] integerValue];
        long value2 = [entryDict[kDelayRepsKey] integerValue];
        NSLog(@" array[%ld]: delayStim %ld delayReps %ld", c, value, value2);
    }
}

// Get the parameters from user defaults that control what trials are displayed in a block, and put them
// into a structure. Notably, get the number of delays for the left targets and the specific values

+ (void)updateBlockStatus;
{
    // Because we can cause a reset, and resets can lead to an updateBlockStatus, prevent overruns.
    if (updateLock == nil) {
        updateLock = [[NSLock alloc] init];
    }
    if (![updateLock tryLock]) {
        return;
    }
    long dialogDelays = [abTask.defaults integerForKey:kABNumDelaysKey];   // what the user sees
    abTask.pBS->numDelays = dialogDelays + 1;                       // +1 for the 0 delay setting used internally
    abTask.pBS->blockLimit = [abTask.defaults integerForKey:kABBlockLimitKey];
    
    // Before loading the blockStatus values, make sure that the array is displayed sorted by the stim delays
    NSSortDescriptor *sortDesc = [[NSSortDescriptor alloc] initWithKey:kDelayStimKey ascending:YES];
    NSArray<NSSortDescriptor *> *sortDescriptors = [NSArray arrayWithObject:sortDesc];
    abTask.delayArrayController.sortDescriptors = sortDescriptors;
    [abTask.delayArrayController rearrangeObjects];

    // The display sorting is not the same as the array sorting, so we need to sort the array we receive as well
    NSMutableArray *userArray = [NSMutableArray arrayWithArray:[abTask.defaults arrayForKey:kABDelayArrayKey]];
    [userArray sortUsingDescriptors:sortDescriptors];
    
    // Check whether the number of delays has changed
    long oldNum = userArray.count;
    if (oldNum > dialogDelays) {                         // fewer than before, truncate the table
        [userArray removeObjectsInRange:NSMakeRange(dialogDelays, oldNum - dialogDelays)];
    }
    else if (oldNum < dialogDelays) {                    // more than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:@1L, kDelayStimKey,
                                            @1L, kDelayRepsKey, nil];
        for (long index = oldNum; index < dialogDelays; index++) {
            [userArray addObject:changeEntry];
        }
    }
    // If we've changed the array, post update the array in defaults
    BOOL mustReset = (oldNum != dialogDelays);
    if (mustReset) {
        [userArray sortUsingDescriptors:sortDescriptors];
        [abTask.observerKeys removeObserver:abTask forKey:kABDelayArrayKey leaveLocked:YES];
        [abTask.defaults setObject:[NSMutableArray arrayWithArray:userArray] forKey:kABDelayArrayKey];
        [abTask.delayArrayController rearrangeObjects];
        [abTask.observerKeys addObserver:abTask forKey:kABDelayArrayKey alreadyLocked:YES];
    }

    // The stimulus delays are associated with indices 1 through (numDelays - 1).  Index 0 is used
    // for the singleton stimuli.  There are as many of those as their are of delays.  This way each
    // target appears alone and paired equally often, and when paired it is first and second (delayed)
    // equally often.
    abTask.pBS->numRepsEachDelay[0] = 0;
    for (long delay = 1; delay < abTask.pBS->numDelays; delay++) {
        NSDictionary *entryDict = userArray[delay - 1];         // user array has no zero index entry (no delay)
        long delayStim = [entryDict[kDelayStimKey] integerValue];
        mustReset |= (abTask.pBS->delayStim[delay] != MAX(delayStim, 1));
        abTask.pBS->delayStim[delay] = MAX(delayStim, 1);
        long numReps = [entryDict[kDelayRepsKey] integerValue];
        abTask.pBS->numRepsEachDelay[0] += numReps;
        mustReset |= (abTask.pBS->numRepsEachDelay[delay] != numReps);
        abTask.pBS->numRepsEachDelay[delay] = numReps;
    }
    abTask.pBS->totalRepsPerBlock = abTask.pBS->numRepsEachDelay[0] * kNumTrialTypes;
    [updateLock unlock];
    [abTask.dataDoc putEvent:@"blockStatus" withData:abTask.pBS];
    if (mustReset) {
        [ABUtilities requestReset];
    }
}

@end
