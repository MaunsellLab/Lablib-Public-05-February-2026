/*
MTNStimuli.m
Stimulus generation for MTNAN
March 29, 2003 JHRM
*/

#import "MTN.h"
#import "MTNAN.h"
#import "MTNStimuli.h"
#import "MTNUtilities.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLVisualStimParams.h>

#define kMTNWholeDriftCyclesKey @"MTNWholeDriftCycles"
#define kStimulusMonitorID      @"MTNAN Stimulus"
#define kRandomTaskStim         (rand() % kRFStimTypes)
#define kRandomVisTaskStim      (kNullStim + (rand() % (kRFStimTypes - 1)))

typedef NS_ENUM (short, StimIndexType) {kContIndex = 0, kDirIndex, kNumStimIndices};
typedef struct StimIndexSet {
    unsigned short RF0[2];
    unsigned short RF1[2];
} StimIndexSet;

long            currentRFIndex;
long            currentTaskIndex;
long            lastRFOffFrame;
long            lastRFOnFrame;
unsigned short  nextRFStimIndex;
unsigned short  *stimSequence;
StimDesc        taskStimDesc;
NSMutableArray  *taskStimList;
StimDesc        RFStimDesc0;
StimDesc        RFStimDesc1;
NSMutableArray  *RFStimList0;
NSMutableArray  *RFStimList1;

@interface MTNStimuli()

@property long  lastOffFrame;
@property long  lastOnFrame;
@property TrialDesc trial;

@end

@implementation MTNStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
    free(stimSequence);
}

// Load the text field in the stimulus dialog with the gabor separation in units of sigma
//- (void)displayGaborSeparation;
//{
//    NSUserDefaults *defaults  = [NSUserDefaults standardUserDefaults];
//    float sepDeg = [defaults floatForKey:kMTNGaborSepDegKey];
//    [defaults setFloat:sepDeg + 0.0001 forKey:kMTNGaborSepDegKey];
//}

- (void)displayTarget;
{
    StimDesc stimDesc;
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTNTargetDisplayMSKey];
    
    if (targetOnMS <= 0 || self.stimulusOn || self.targetOn) {
        return;
    }
    for (id entry in taskStimList) {
        [entry getValue:&stimDesc];
        if (stimDesc.listType != kTargetStim) {
            continue;
        }
        LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
        stimParams.onFrame = 0;
        stimParams.offFrame = targetOnMS / 1000.0 * task.stimController.frameRateHz;
        stimParams.azimuthDeg = stimDesc.azimuthDeg;
        stimParams.elevationDeg = stimDesc.elevationDeg;
        stimParams.directionDeg = stimDesc.directionDeg;
        stimParams.contrast = stimDesc.contrast;
        NSMutableArray *gaborStimList = [NSMutableArray arrayWithObject:stimParams];
        LLGabor *gabor = self.gabors[kTaskGabor];
        [gabor setStimSequence:gaborStimList];
        self.targetOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObject:gabor] photodiodeFrame:0];
        break;
    }
}

- (void)dumpStimList:(NSArray *)stimList;
{
    StimDesc stimDesc;
    NSString *stimTypes[] = {@"none", @"null", @"pref"};
    NSString *listTypes[] = {@"   nil", @" valid", @"target", @"frtPad", @"bckPad"};

    NSLog(@"\n");
    NSLog(@"      dir   on  off   type dir cont index");
    for (long index = 0; index < stimList.count; index++) {
        [stimList[index] getValue:&stimDesc];
        NSString *typeString = (stimDesc.stimType >= 0) ? stimTypes[stimDesc.stimType] : @"  RF";
        NSLog(@"%3ld  %@%5ld%5ld %@ %3.0f %.2f %.4d", index, typeString, stimDesc.stimOnFrame, stimDesc.stimOffFrame,
              listTypes[stimDesc.listType], stimDesc.directionDeg, stimDesc.contrast, stimDesc.stimIndex);
    }
    NSLog(@"\n");
}

- (void)dumpStimSequence;
{
    StimDesc stimDesc;
    NSString *string0 = @"Sequence:  ";
    NSString *string1 = @"Interstim: ";

    for (long index = 0; index < taskStimList.count; index++) {
        string0 = [string0 stringByAppendingFormat:@"%@ ",
                    [MTNUtilities stringForStimDescEntry:taskStimList entryIndex:index trialDesc:self.trial]];
    }
    NSLog(@"%@", string0);
    for (long index = 0; index < taskStimList.count - 1; index++) {
        [[taskStimList objectAtIndex:index] getValue:&stimDesc];
        long offFrame = stimDesc.stimOffFrame;
        [[taskStimList objectAtIndex:index + 1] getValue:&stimDesc];
        string1 = [string1 stringByAppendingFormat:@"%2ld ", stimDesc.stimOnFrame - offFrame];
    }
    NSLog(@"%@", string1);
}

- (void)fixSpotOn;
{
    self.fixSpot.onFrame = 0;
    self.fixSpot.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    static long stimCount = 0;
    
    // First check whether we are in the optional target display at the end of a trial
    if (self.targetOn) {
        for (long index = 0; index < states.count; index++) {
            if (stimuli[index] == self.gabors[kTaskGabor]) {
                long stimState = ((NSNumber *)states[index]).longValue;
                if (stimState & kStimOff) {
                    self.targetOn = NO;
                    break;
                }
            }
        }
        return;
    }
    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        stimCount = 0;
        [self.monitor reset];
        self.stimSequenceUnderway = YES;
        if ([[task.dataController nameOfDeviceForDataOfType:@"photodiode"] isEqualToString:@"Synthetic"]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        if (stimuli[index] == self.gabors[kTaskGabor]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                self.lastOffFrame = self.stimFrame;
                if (taskStimDesc.stimType != kNoStim) {
                    [task.dataDoc putEvent:@"stimulusOff" withData:&currentTaskIndex];
                    [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
                    [task.digitalOut outputEventName:@"stimulusOff" withData:currentTaskIndex];
                }
                if (++currentTaskIndex < taskStimList.count) {
                    [taskStimList[currentTaskIndex] getValue:&taskStimDesc];
                }
                // If there was no target (catch trial), we nevertheless need to set a valid targetOnFrame time (now)
                // because the behaveMonitor won't recognize that the trial has ended. The MTNStimulate state monitors
                // targetOnFrame and will advance to endTrial on catch trials.
                else {
                    if (self.targetOnFrame < 0) {
                        self.targetOnFrame = self.stimFrame;
                    }
                    self.stimSequenceUnderway = self.stimulusOn = NO;
                }
                stimCount++;
            }
            if (stimState & kStimOn) {
                self.lastOnFrame = self.stimFrame;
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentTaskIndex];
                [task.digitalOut outputEventName:@"stimulusOn" withData:currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimDesc" withData:&taskStimDesc];
                if (taskStimDesc.listType == kTargetStim && self.targetOnFrame < 0) {
                    self.targetOnFrame = self.stimFrame;
                    [task.behaveMonitor markTargetOn];
                    [task.dataDoc putEvent:@"targetOn"];
                    [task.digitalOut outputEventName:@"targetOn" withData:currentTaskIndex];
               }
            }
        }
        if (stimuli[index] == self.gabors[kRFGabor0]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentRFIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
//                [task.digitalOut outputEventName:@"stimulusOff" withData:currentRFIndex];
                if (++currentRFIndex < RFStimList0.count) {
                    [RFStimList0[currentRFIndex] getValue:&RFStimDesc0];
                    [RFStimList1[currentRFIndex] getValue:&RFStimDesc1];
                }
                lastRFOffFrame = self.stimFrame;
            }
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimDesc" withData:&RFStimDesc0];
                [task.dataDoc putEvent:@"stimDesc" withData:&RFStimDesc1];
                lastRFOnFrame = self.stimFrame;
            }
        }
    }
    if (self.abortStimuli) {
        [task.stimController disable:self.gabors];
        self.stimSequenceUnderway = self.stimulusOn = NO;
    }
    self.stimFrame++;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:kStimulusMonitorID  description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / task.stimController.frameRateHz];
    taskStimList = [[NSMutableArray alloc] init];
    RFStimList0 = [[NSMutableArray alloc] init];
    RFStimList1 = [[NSMutableArray alloc] init];
    _stimulusOn = NO;
    stimSequence = malloc(kStimPerBlock * sizeof(unsigned short));
    // Create and initialize the visual stimuli
    _gabors = [[NSMutableArray alloc] init];
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    for (long g = 0; g < kNumLocations; g++) {
        LLGabor *theGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
        theGabor.achromatic = YES;
        [theGabor bindValuesToKeysWithPrefix:(g == kTaskGabor) ? @"MTN0" : @"MTN"];
        [_gabors addObject:theGabor];
    }
    stimDesc.type = kFixTarget;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"MTN"];
    return self;
}

- (void)insertInList:(NSMutableArray *)list atIndex:(long)index listType:(ListType)listType
                        stimType:(RFStimType)stimType contrast:(float)contrast;
{
    StimDesc stimDesc;

    stimDesc.listType = listType;
    stimDesc.stimType = stimType;
    stimDesc.contrast = contrast;
    index = (index < 0 || index > taskStimList.count) ? list.count : index;
    [list insertObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)] atIndex:index];
}

/*
makeStimLists

The task list is a randomly selected series of stimuli (P, N and 0) with the task target in the specified targetIndex
position (0 based counting).  There is one and only one target on each trial.
 
The two RF lists are made so that each stimulus pairing in the RF appears n times before any appears (n+1). In the
simplest case, we just draw n unused entries from the done table according the the current stimulus sequence. If there
are fewer than n entries remaining, we take them all, clear the table, and then proceed. Provisions are made for the
case where several full tables' worth will be needed to make the list (although that should never happen with normal
trial lengths).

Two types of padding stimuli are used for the lists.  Back padding stimuli are inserted in the list after the target,
so that the stream of stimuli continues through the reaction time window. Front stimuli are also optionally put at
the start of the trial. It is standard to exclude at least the first one (or more) stimulus presentation from analysis,
and this is achieved with padding stimuli.  This eliminates stimulus presentations that might not be adapted. The number of
padding stimuli at the end of the trial is determined by stimRateHz and reactTimeMS.  The number of padding stimuli
at the start of the trial is determined by rate of presentation and stimLeadMS.  Note that it is possible to set
parameters so that there will never be anything except targets and padding stimuli (e.g., with a short maxTargetS and
a long stimLeadMS).
*/

- (void)makeStimLists;
{
    ListType listType;
    StimDesc stimDesc;
    
    // We need to set targetOnFrame to -1 here, and not in startStimulus because we use it to flag fix-only trials
    // where the animal broke fixation before getting through the fixation period (in which we never reach startStimulus).
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.targetOnFrame = -1;
    [taskStimList removeAllObjects];                           // clear the stimLists in prep for loading
    self.trial = task.trial;                                   // save for presetting and tallying
    
    // Start the taskStimList with a random visible base stimulus, followed by random stimuli
    [self insertInList:taskStimList atIndex:-1 listType:kFrontPadding stimType:kRandomVisTaskStim contrast:1.0];
    if (self.trial.catchTrial) {
        for (long s = 0; taskStimList.count < self.trial.numTaskStim; s++) {
            [self insertInList:taskStimList atIndex:-1  listType:kValidStim stimType:kRandomTaskStim contrast:1.0];
        }
    }
    else {
        for (long s = 0; taskStimList.count < self.trial.targetIndex; s++) {
            // The monkey was not liking having 1/3 task stimuli invisible, so we've titrated that down.
//            [self insertInList:taskStimList atIndex:-1  listType:kValidStim stimType:kRandomTaskStim contrast:1.0];
            RFStimType theType = ((rand() % 5) == 0) ? kNoStim : kRandomVisTaskStim;
            [self insertInList:taskStimList atIndex:-1  listType:kValidStim stimType:theType contrast:1.0];
        }
        // Load the target stimulus, using a randomly selected base direction
        if (self.trial.targetIndex < self.trial.numTaskStim) {
            [self insertInList:taskStimList atIndex:-1 listType:kTargetStim stimType:kRandomVisTaskStim contrast:1.0];
        }
    }
    // Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.
    listType = ([defaults boolForKey:kMTNChangePersistsKey]) ? kTargetStim : kBackPadding;
    while (taskStimList.count < self.trial.numTaskStim) {
        [self insertInList:taskStimList atIndex:-1 listType:listType stimType:kRandomVisTaskStim contrast:1.0];
    }
    // Force stimuli to drift for an integer number of stimulus cycles
    long stimDurMS = [defaults integerForKey:kMTNStimDurationMSKey];
    float frameRateHz = task.stimController.frameRateHz;
    long stimDurFrames = stimDurMS / 1000.0 * frameRateHz;
    float temporalFreqHz = ((LLGabor *)self.gabors[kTaskGabor]).temporalFreqHz;
    if (temporalFreqHz > 0 && [defaults boolForKey:kMTNWholeDriftCyclesKey]) {
        float framedStimDurMS = stimDurFrames / frameRateHz * 1000.0;   // stimDur rounded to integer frames
        float temporalPeriodMS = 1000.0 / temporalFreqHz;
        temporalPeriodMS = framedStimDurMS / MAX(1, round(framedStimDurMS / temporalPeriodMS));
        ((LLGabor *)self.gabors[kTaskGabor]).temporalFreqHz = 1000.0 / temporalPeriodMS;
    }
    // Now the list is complete.  We make a pass through the list loading the stimulus presention frames and the
    // stimulus directions.  At the same time, for instruction trials we set all the uncued stimuli to kNull, so
    // nothing will appear in those locations.
    float baseDirectionDeg = [defaults floatForKey:@"MTN0GaborDirectionDeg"];
    long nextStimOnFrame = 0;
    float targetDirectionDeg = -1;
    // preload the locations for the gabors
    NSPoint aziEleDeg[kNumLocations];
    for (long s = 0; s < kNumLocations; s++) {
        aziEleDeg[s] = [MTNUtilities gaborAziEleDeg:s];
    }
    RFStimType targetStimType = kNoStim;
    BOOL allVisible = [defaults boolForKey:kMTNAllVisibleKey];
    long interStimFrames = [defaults integerForKey:kMTNInterstimMSKey] / 1000.0 * frameRateHz;
    long interJitterTauMS = [defaults integerForKey:kMTNInterstimJitterTauMSKey];
    long jitteredFrames;
    for (long stim = nextStimOnFrame = 0; stim < taskStimList.count; stim++) {
        [taskStimList[stim] getValue:&stimDesc];
        for (long s = 0; s < kNumLocations; s++)  {
            stimDesc.stimLoc = kTaskGabor;
            stimDesc.azimuthDeg = aziEleDeg[s].x;
            stimDesc.elevationDeg = aziEleDeg[s].y;
            stimDesc.contrast = (stimDesc.stimType == kNoStim && !allVisible && !self.trial.instructTrial) ? 0.0 : 1.0;
            stimDesc.directionDeg = (stimDesc.stimType == kNullStim) ? baseDirectionDeg + 180.0 : baseDirectionDeg;
            if (stimDesc.listType == kTargetStim) {
                if (targetDirectionDeg == -1) {        // save first target values in case change persists
                    targetDirectionDeg = stimDesc.directionDeg + self.trial.directionChangeDeg;
                    targetStimType = stimDesc.stimType;
                    _trial.targetOnTimeMS = nextStimOnFrame * 1000.0 / task.stimController.frameRateHz;
                }
                stimDesc.directionDeg = targetDirectionDeg;
                stimDesc.stimType = targetStimType;
            }
            stimDesc.directionDeg += (stimDesc.directionDeg >= 0.0) ? 0.0 : 360.0;
            stimDesc.directionDeg -= (stimDesc.directionDeg < 360.0) ? 0.0 : 360.0;
            stimDesc.contIndex = stimDesc.dirIndex = 0;      // unused for task stim
        }
        // set the on and off frames
        stimDesc.stimOnFrame = nextStimOnFrame;
        stimDesc.stimOffFrame = stimDesc.stimOnFrame + MAX(1, stimDurFrames);
        stimDesc.stimIndex = stim;
        if (interJitterTauMS <= 0) {
            jitteredFrames = 0;
        }
        else {
            do {
                jitteredFrames = -interJitterTauMS * log(1.0 - ((rand() % 10000) / 10000.0)) / 1000.0 * frameRateHz;
            } while (jitteredFrames > 0.400 * frameRateHz);
        }
        nextStimOnFrame = stimDesc.stimOffFrame + interStimFrames + jitteredFrames;
        [taskStimList replaceObjectAtIndex:stim withObject:
                                                [NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
    }
    
    // Now that the task stim list is finalized, we can prepare the RF stim lists. We prepare valid lists for all
    // trials, although they won't really be used or tallied on instruction trials.
    [RFStimList0 removeAllObjects];
    [RFStimList1 removeAllObjects];
    long RFStimMS = [defaults integerForKey:kMTNRFStimDurMSKey];
    long RFInterstimMS = [defaults integerForKey:kMTNRFInterstimDurMSKey];
    stimDurFrames = RFStimMS / 1000.0 * frameRateHz;
    long interstimDurFrames = RFInterstimMS / 1000.0 * frameRateHz;
    long numRFStim = MAX(1, (self.trial.targetOnTimeMS + task.behaveMonitor.reactMS) / (RFStimMS + RFInterstimMS));
    long lastValidRFStim = (self.trial.targetOnTimeMS - RFStimMS) / (RFStimMS + RFInterstimMS);
    long numLeadStim = ceil([defaults integerForKey:kMTNRFStimLeadMSKey] / ((float)RFStimMS + RFInterstimMS));
    StimDesc RFSD0, RFSD1;
    RFSD0.azimuthDeg = aziEleDeg[kRFGabor0].x;
    RFSD0.elevationDeg = aziEleDeg[kRFGabor0].y;
    RFSD1.azimuthDeg = aziEleDeg[kRFGabor1].x;
    RFSD1.elevationDeg = aziEleDeg[kRFGabor1].y;
    nextStimOnFrame = 0;
    for (long stim = 0; stim < numRFStim; stim++) {
        long stimIndex = (nextRFStimIndex + stim - numLeadStim) % kStimPerBlock;
        stimIndex += (stimIndex < 0) ? kStimPerBlock : 0;
        if (stim > lastValidRFStim) {
            RFSD0.listType = RFSD1.listType = kBackPadding;
        }
        else {
            RFSD0.listType = RFSD1.listType = (stim < numLeadStim) ? kFrontPadding : kValidStim;
        }
        RFSD0.stimLoc = kRFGabor0;
        RFSD1.stimLoc = kRFGabor1;
        RFSD0.stimType = RFSD1.stimType = -1;
        RFSD0.stimIndex = RFSD1.stimIndex = stimSequence[stimIndex];
        StimIndexSet indexSet = [self stimIndicesFromSeqIndex:stimSequence[stimIndex]];
        RFSD0.contIndex = indexSet.RF0[kContIndex];
        RFSD1.contIndex = indexSet.RF1[kContIndex];
        RFSD0.dirIndex = indexSet.RF0[kDirIndex];
        RFSD1.dirIndex = indexSet.RF1[kDirIndex];
        RFSD0.directionDeg = [MTNUtilities directionDegForIndex:(indexSet.RF0[kDirIndex])];
        RFSD1.directionDeg = [MTNUtilities directionDegForIndex:indexSet.RF1[kDirIndex]];
        if (self.trial.instructTrial) {
            RFSD0.contrast = RFSD1.contrast = 0;
        }
        else {
            RFSD0.contrast = [MTNUtilities contrastForIndex:indexSet.RF0[kContIndex]];
            RFSD1.contrast = [MTNUtilities contrastForIndex:indexSet.RF1[kContIndex]];
        }
        RFSD0.stimOnFrame = RFSD1.stimOnFrame = nextStimOnFrame;
        RFSD0.stimOffFrame = RFSD1.stimOffFrame = nextStimOnFrame + stimDurFrames;
        nextStimOnFrame += stimDurFrames + interstimDurFrames;

        [RFStimList0 addObject:[NSValue valueWithBytes:&RFSD0 objCType:@encode(StimDesc)]];
        [RFStimList1 addObject:[NSValue valueWithBytes:&RFSD1 objCType:@encode(StimDesc)]];
    }
    task.trial = self.trial;
//    [self dumpStimList:taskStimList];
}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    [self.gabors makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    _fixSpot = nil;
    _gabors = nil;
}

// Pick a new stimulus sequence.  The order is random, except we do not want two successive blank stimuli in any
// location.  Blanks in location 0 are values 0, 1, and 2;  Blanks in location 1 are values 0, 3, and 6.  No two
// elements in either sequence can be successive in the sequence, including wraps.  After scrambling, we simply
// check whether that has happened and try again if it has.

- (void)shuffleStimSequence;
{
    BOOL successiveBlanks;
    long orderedSequence[kStimPerBlock];
    
    do {
        for (long index = 0; index < kStimPerBlock; index++) {   // must reload each pass through the loop
            orderedSequence[index] = index;
        }
        for (long index = 0; index < kStimPerBlock; index++) {   // set stimSequence into a random order
            long selected = (rand() % (kStimPerBlock - index));
            stimSequence[index] = orderedSequence[selected];
            for ( ; selected < kStimPerBlock - index - 1; selected++) {
                orderedSequence[selected] = orderedSequence[selected + 1];
            }
        }
        successiveBlanks = NO;
        for (long index = 0; index < kStimPerBlock; index++) {
            unsigned short thisIndex = stimSequence[index];
            unsigned short nextIndex = stimSequence[(index + 1) % kStimPerBlock];
            if ((thisIndex >= kNumVisPairs && thisIndex< kNumVisPairs + kNumVisSingles) || thisIndex == kBlankPair) {
                if ((nextIndex >= kNumVisPairs &&
                                            nextIndex < kNumVisPairs + kNumVisSingles) || nextIndex == kBlankPair) {
                    successiveBlanks = YES;
                   break;
                }
            }
            if ((thisIndex >= kNumVisPairs + kNumVisContrasts &&
                thisIndex < kNumVisPairs + kNumVisContrasts * kNumVisSingles) || thisIndex == kBlankPair) {
                if ((nextIndex >= kNumVisPairs + kNumVisContrasts &&
                        nextIndex < kNumVisPairs + kNumVisContrasts * kNumVisSingles) || nextIndex == kBlankPair) {
                    successiveBlanks = YES;
                   break;
                }
            }
        }
    } while (successiveBlanks);
    nextRFStimIndex = 0;
}

- (void)startStimuli;
{
    StimDesc stimDesc;
//    VisualStimParams stimParams;
    long diodeDelayMS = -1;
    StimDesc *pCurrentStimDesc[kNumLocations] = {&RFStimDesc0, &RFStimDesc1, &taskStimDesc};
    NSArray *stimLists[kNumLocations] = {RFStimList0, RFStimList1, taskStimList};

    if (!self.stimulusOn) {
        self.firstFrame = self.lastOffFrame = self.lastOnFrame = -1;
        self.stimFrame = currentTaskIndex = currentRFIndex = 0;
        self.stimulusOn = YES;
        self.abortStimuli = NO;
        for (long g = 0; g < kNumLocations; g++) {
            [stimLists[g][0] getValue:pCurrentStimDesc[g]];
            LLGabor *gabor = self.gabors[g];
            NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
            for (id entry in stimLists[g]) {
                [entry getValue:&stimDesc];
                LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
                stimParams.onFrame = stimDesc.stimOnFrame;
                stimParams.offFrame = stimDesc.stimOffFrame;
                stimParams.azimuthDeg = pCurrentStimDesc[g]->azimuthDeg;
                stimParams.elevationDeg = pCurrentStimDesc[g]->elevationDeg;
                stimParams.directionDeg = stimDesc.directionDeg;
                stimParams.contrast = stimDesc.contrast;
                [gaborStimList addObject:stimParams];
                                // We need to tell the behaveMonitor how long between the sequence start and the target onset
                // We need to tell the behaveMonitor how long between the sequence start and the target onset
                if (g == kTaskGabor && !task.trial.catchTrial && diodeDelayMS < 0 &&
                                                                    stimDesc.listType == kTargetStim)  {
                    diodeDelayMS = stimDesc.stimOnFrame / task.stimController.frameRateHz * 1000;
                    task.behaveMonitor.diodeDelayMS = diodeDelayMS;
                }
            }
            [gabor setStimSequence:gaborStimList];
        }
        if (task.trial.catchTrial) {
            id entry = [taskStimList lastObject];
            [entry getValue:&stimDesc];
            task.behaveMonitor.diodeDelayMS = stimDesc.stimOnFrame / task.stimController.frameRateHz * 1000;
        }
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        NSArray *names = [NSArray arrayWithObjects:@"azimuth", @"elevation", @"temporalFreq", @"orientation",
                                            @"spatialFreq", @"radius", @"sigma", nil];
        float data[] = {[defaults floatForKey:kMTNRFAzimuthDegKey], [defaults floatForKey:kMTNRFElevationDegKey],
            [defaults floatForKey:@"MTNGaborTemporalFreqHz"], [defaults floatForKey:@"MTNGaborDirectionDeg"],
            [defaults floatForKey:@"MTNGaborSpatialFreqCPD"], [defaults floatForKey:@"MTNGaborRadiusDeg"],
            [defaults floatForKey:kMTNGaborSigmaDegKey]};
        [task.digitalOut outputEventNames:names withData:data];
        [task.stimController atomicEnable:self.gabors photodiodeFrame:0];
    }
}

// Take an index for one of the stimuli (out of kStimPerBlock), and return the index values defining the stimulus
// at each of the RF locations (contrast index, direction index)
- (StimIndexSet)stimIndicesFromSeqIndex:(unsigned short)stimSeqIndex;
{
    static StimIndexSet indexSet;
    
    if (stimSeqIndex < kNumVisPairs) {
        indexSet.RF0[kDirIndex] = stimSeqIndex % kNumDirections;
        indexSet.RF1[kDirIndex] = (stimSeqIndex / kNumDirections) % kNumDirections;
        indexSet.RF0[kContIndex] = stimSeqIndex / (kNumDirections * kNumDirections) % kNumVisContrasts + 1;
        indexSet.RF1[kContIndex] = stimSeqIndex / (kNumDirections * kNumDirections) / kNumVisContrasts + 1;
    }
    else if (stimSeqIndex < kNumVisPairs + kNumVisSingles) {
        indexSet.RF0[kDirIndex] = (stimSeqIndex - kNumVisPairs) % kNumDirections;
        indexSet.RF1[kDirIndex] = 0;
        indexSet.RF0[kContIndex] = (stimSeqIndex - kNumVisPairs) / kNumDirections + 1;
        indexSet.RF1[kContIndex] = 0;
    }
    else if (stimSeqIndex < kNumVisPairs + kNumVisSingles * kNumVisContrasts) {
        indexSet.RF0[kDirIndex] = 0;
        indexSet.RF1[kDirIndex] = (stimSeqIndex - kNumVisPairs - kNumVisSingles) % kNumDirections;
        indexSet.RF0[kContIndex] = 0;
        indexSet.RF1[kContIndex] = (stimSeqIndex - kNumVisPairs - kNumVisSingles) / kNumDirections + 1;
        
    }
    else if (stimSeqIndex == kBlankPair) {
        indexSet.RF0[kContIndex] = indexSet.RF1[kContIndex] = 0;
        indexSet.RF0[kDirIndex] = indexSet.RF1[kDirIndex] = 0;
    }
    else {
        NSLog(@"MTCStim:stimIndicesFromSeqIndex: unexpected stimulus index: stimSeqIndex");
    }
    return indexSet;
}

// Stop displaying all stimuli, including fix spot
- (void)stopAllStimuli;
{
    [task.stimController disable:[NSArray arrayWithObject:self.fixSpot]];
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

// The valid stimuli in RFStimList0 and RFStimList1 are synchronous, so we only need to look at one list
- (void)tallyStimuli;
{
    StimDesc stimDesc;

    for (id entry in RFStimList0) {
        [entry getValue:&stimDesc];
        if (stimDesc.listType == kValidStim) {
            nextRFStimIndex++;
            if (--task.pBS->stimRemainingInBlock <= 0) {
                if (++task.pBS->blocksDone >= task.pBS->blockLimit) {
                    task.mode = kTaskStopping;
                }
                task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock;
            }
        }
    }
    [task.diagnosticsController addStimList0:RFStimList0 stimList1:RFStimList1];
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
