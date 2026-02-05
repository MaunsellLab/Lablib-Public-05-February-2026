/*
MTDStimuli.m
Stimulus generation for MTND
March 29, 2003 JHRM
*/

#import "MTD.h"
#import "MTND.h"
#import "MTDStimuli.h"
#import "MTDUtilities.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLVisualStimParams.h>

#define kMTDWholeDriftCyclesKey @"MTDWholeDriftCycles"
#define kStimulusMonitorID      @"MTND Stimulus"
#define kRandomTaskStim         (rand() % kNumStimTypes)
#define kRandomVisTaskStim      (kNullStim + (rand() % (kNumStimTypes - 1)))

typedef struct StimIndexSet {
    unsigned short RF0[2];
    unsigned short RF1[2];
} StimIndexSet;

long            currentRFIndex;
long            currentTaskIndex;
long            blocksDone[kMaxOffsets][kNumStimTypes][kNumStimTypes];
long            lastRFOffFrame;
long            lastRFOnFrame;
unsigned short  nextRFStimIndex;
StimDesc        taskStimDesc;
NSMutableArray  *taskStimList;
StimDesc        RFStimDesc0;
StimDesc        RFStimDesc1;
NSMutableArray  *RFStimList0;
NSMutableArray  *RFStimList1;

@interface MTDStimuli()

@property long  lastOffFrame;
@property long  lastOnFrame;
@property TrialDesc trial;

@end

@implementation MTDStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)displayTarget;
{
    StimDesc stimDesc;
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTDTargetDisplayMSKey];
    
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
        stimParams.contrast = 1.0;
        NSMutableArray *gaborStimList = [NSMutableArray arrayWithObject:stimParams];
        LLGabor *gabor = self.gabors[kTaskGabor];
        [gabor setStimSequence:gaborStimList];
        self.targetOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObject:gabor] photodiodeFrame:0];
        break;
    }
}

- (void)doRFStep:(BOOL)stepCW;
{
    if (task.pBS->numOffsets < 1) {         // Can't step if there are no offsets
        return;
    }
    BOOL testCW = ![task.defaults boolForKey:kMTDTestDirectionKey];
    long stepIndex = (stepCW && testCW) || (!stepCW && !testCW) ? 1 : (task.pBS->numOffsets - 1) / 2 + 1;
    [task.defaults setFloat:task.pBS->azimuthDeg[stepIndex] forKey:kMTDRFAzimuthDegKey];
    [task.defaults setFloat:task.pBS->elevationDeg[stepIndex] forKey:kMTDRFElevationDegKey];
    [MTDUtilities updateBlockStatus];
}

- (void)dumpStimList:(NSArray *)stimList title:(NSString *)title;
{
    StimDesc stimDesc;
    NSString *stimTypes[] = {@"none", @"null", @"pref"};
    NSString *listTypes[] = {@"   nil", @" valid", @"target", @"frtPad", @"bckPad"};

    NSLog(@"\n%@", title);
    NSLog(@"      dir   on  off   type dir  cont step center offset");
    for (long index = 0; index < stimList.count; index++) {
        [stimList[index] getValue:&stimDesc];
        NSString *typeString = (stimDesc.stimType >= 0) ? stimTypes[stimDesc.stimType] : @"  RF";
        NSLog(@"%3ld  %@%5ld%5ld %@ %3.0f %5.2f   %2hd     %2hd      %2hd",
              index, typeString, stimDesc.stimOnFrame, stimDesc.stimOffFrame,
              listTypes[stimDesc.listType], stimDesc.directionDeg, stimDesc.contrast,
              stimDesc.stepIndex, stimDesc.centerIndex, stimDesc.offsetIndex);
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
                    [MTDUtilities stringForStimDescEntry:taskStimList entryIndex:index trialDesc:self.trial]];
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
        [self.monitor reset];
        self.stimSequenceUnderway = YES;
        if ([task.dataController syntheticPhotodiode]) {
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
                [task.digitalOut outputEventName:@"stimulusOff" withData:currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
                if (++currentTaskIndex < taskStimList.count) {
                    [taskStimList[currentTaskIndex] getValue:&taskStimDesc];
                }
                // If there was no target (catch trial), we nevertheless need to set a valid targetOnFrame time (now)
                // because the behaveMonitor won't recognize that the trial has ended. The MTDStimulate state monitors
                // targetOnFrame and will advance to endTrial on catch trials.
                else {
                    if (self.targetOnFrame < 0) {
                        self.targetOnFrame = self.stimFrame;
                    }
                    self.stimSequenceUnderway = self.stimulusOn = NO;
                }
            }
            if (stimState & kStimOn) {
                self.lastOnFrame = self.stimFrame;
                [task.digitalOut outputEventName:@"stimulusOn" withData:currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                taskStimDesc.frameRendered = self.stimFrame;
                [task.dataDoc putEvent:@"stimDesc" withData:&taskStimDesc];
                if (taskStimDesc.listType == kTargetStim && self.targetOnFrame < 0) {
                    self.targetOnFrame = self.stimFrame;
                    [task.behaveMonitor markTargetOn];
                    [task.digitalOut outputEventName:@"targetOn" withData:currentTaskIndex];
                    [task.dataDoc putEvent:@"targetOn"];
               }
            }
        }
        if (stimuli[index] == self.gabors[kRFGabor0]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentRFIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
                if (++currentRFIndex < RFStimList0.count) {
                    [RFStimList0[currentRFIndex] getValue:&RFStimDesc0];
                    [RFStimList1[currentRFIndex] getValue:&RFStimDesc1];
                }
                lastRFOffFrame = self.stimFrame;
            }
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                RFStimDesc0.frameRendered = RFStimDesc1.frameRendered = self.stimFrame;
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
    // Create and initialize the visual stimuli
    _gabors = [[NSMutableArray alloc] init];
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    for (LocType g = kRFGabor0; g < kNumLocations; g++) {
        stimDesc.renderLayer = kNumLocations - g;               // MUST set kGabor0 in front of kGabor1
        LLGabor *theGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
        theGabor.achromatic = YES;
        [theGabor bindValuesToKeysWithPrefix:(g == kTaskGabor) ? @"MTD0" : @"MTD"];
        [_gabors addObject:theGabor];
    }
    stimDesc.type = kFixTarget;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"MTD"];
    return self;
}

- (void)insertInList:(NSMutableArray *)list atIndex:(long)index listType:(ListType)listType
                        stimType:(StimType)stimType contrast:(float)contrast;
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
    long s;
    ListType listType;
    StimDesc stimDesc;
    
    // Task Stim List
    // We need to set targetOnFrame to -1 here, and not in startStimulus because we use it to flag fix-only trials
    // where the animal broke fixation before getting through the fixation period (in which we never reach startStimulus).
    self.targetOnFrame = -1;
    [taskStimList removeAllObjects];                           // clear the stimLists in prep for loading
    self.trial = task.trial;                                   // save for presetting and tallying
    
    // Start the taskStimList with a random visible base stimulus, followed by random stimuli
    [self insertInList:taskStimList atIndex:-1 listType:kFrontPadding stimType:kRandomVisTaskStim contrast:1.0];
    if (self.trial.catchTrial) {
        for (s = 0; taskStimList.count < self.trial.numTaskStim; s++) {
            [self insertInList:taskStimList atIndex:-1  listType:kValidStim stimType:kRandomTaskStim contrast:1.0];
        }
    }
    else {
        BOOL allVisible = [task.defaults boolForKey:kMTDAllVisibleKey];
        for (s = 0; taskStimList.count < self.trial.targetIndex; s++) {
            // The monkey was not liking having 1/3 task stimuli invisible, so we've titrated that down.
            StimType theType = ((rand() % 5) == 0 && !allVisible) ? kNoStim : kRandomVisTaskStim;
            [self insertInList:taskStimList atIndex:-1  listType:kValidStim stimType:theType contrast:1.0];
        }
        // Load the target stimulus, using a randomly selected base direction
        if (self.trial.targetIndex < self.trial.numTaskStim) {
            [self insertInList:taskStimList atIndex:-1 listType:kTargetStim stimType:kRandomVisTaskStim contrast:1.0];
        }
    }
    // Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.
    listType = ([task.defaults boolForKey:kMTDChangePersistsKey]) ? kTargetStim : kBackPadding;
    while (taskStimList.count < self.trial.numTaskStim) {
        [self insertInList:taskStimList atIndex:-1 listType:listType stimType:kRandomVisTaskStim contrast:1.0];
    }
    // Force stimuli to drift for an integer number of stimulus cycles
    long stimDurMS = [task.defaults integerForKey:kMTDStimDurationMSKey];
    float frameRateHz = task.stimController.frameRateHz;
    long stimDurFrames = stimDurMS / 1000.0 * frameRateHz;
    float temporalFreqHz = ((LLGabor *)self.gabors[kTaskGabor]).temporalFreqHz;
    if (temporalFreqHz > 0 && [task.defaults boolForKey:kMTDWholeDriftCyclesKey]) {
        float framedStimDurMS = stimDurFrames / frameRateHz * 1000.0;   // stimDur rounded to integer frames
        float temporalPeriodMS = 1000.0 / temporalFreqHz;
        temporalPeriodMS = framedStimDurMS / MAX(1, round(framedStimDurMS / temporalPeriodMS));
        ((LLGabor *)self.gabors[kTaskGabor]).temporalFreqHz = 1000.0 / temporalPeriodMS;
    }
    // Now the list is complete.  We make a pass through the list loading the stimulus presention frames and the
    // stimulus directions.  At the same time, for instruction trials we set all the uncued stimuli to kNull, so
    // nothing will appear in those locations.
    float baseDirectionDeg = [task.defaults floatForKey:@"MTD0GaborDirectionDeg"];
    long nextStimOnFrame = 0;
    float targetDirectionDeg = -1;
    // preload the locations for the gabors
    StimType targetStimType = kNoStim;
    long interStimFrames = [task.defaults integerForKey:kMTDInterstimMSKey] / 1000.0 * frameRateHz;
    long interJitterTauMS = [task.defaults integerForKey:kMTDInterstimJitterTauMSKey];
    float aziDeg = [task.defaults floatForKey:kMTDTaskAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTDTaskElevationDegKey];
    long jitteredFrames;
    for (long stim = 0; stim < taskStimList.count; stim++) {
        [taskStimList[stim] getValue:&stimDesc];
        for (s = 0; s < kNumLocations; s++)  {
            stimDesc.stimLoc = kTaskGabor;
            stimDesc.azimuthDeg = aziDeg;
            stimDesc.elevationDeg = eleDeg;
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
        }
        stimDesc.stepIndex = stimDesc.centerIndex = stimDesc.offsetIndex = stimDesc.offsetDeg = 0;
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
    
    // RF Stim Lists
    // Now that the task stim list is finalized, we can prepare the RF stim lists. We prepare valid lists for all
    // trials, although they won't really be used or tallied on instruction trials.
    [RFStimList0 removeAllObjects];
    [RFStimList1 removeAllObjects];
    long RFStimMS = [task.defaults integerForKey:kMTDRFStimDurMSKey];
    long RFInterstimMS = [task.defaults integerForKey:kMTDRFInterstimDurMSKey];
    float prefDirDeg = [task.defaults floatForKey:kMTDPrefDirDegKey];
    float nonPrefDirDeg = [task.defaults floatForKey:kMTDNonPrefDirDegKey];
    stimDurFrames = RFStimMS / 1000.0 * frameRateHz;
    long interstimDurFrames = RFInterstimMS / 1000.0 * frameRateHz;
    long numRFStim = MAX(1, (self.trial.targetOnTimeMS + task.behaveMonitor.reactMS) / (RFStimMS + RFInterstimMS));
    long lastValidRFStim = (self.trial.targetOnTimeMS - RFStimMS) / (RFStimMS + RFInterstimMS);
    long numLeadStim = ceil([task.defaults integerForKey:kMTDRFStimLeadMSKey] / ((float)RFStimMS + RFInterstimMS));
    StimDesc RFSD0, RFSD1;

    // Make local copies of critical counts that we will use to construct the stimulus lists
    long numSteps = [task.defaults integerForKey:kMTDNumStepsKey];
    long localDone[numSteps * 2 + 1][kNumStimTypes][kNumStimTypes];
    for (long step = 0; step < numSteps * 2 + 1; step++) {
        for (long centerType = kNoStim; centerType < kNumStimTypes; centerType++) {
            for (long offsetType = kNoStim; offsetType < kNumStimTypes; offsetType++) {
                localDone[step][centerType][offsetType] = blocksDone[step][centerType][offsetType];
            }
        }
    }
    long localBlocksDone = task.pBS->blocksDone;
    long localStimRemaining = task.pBS->stimRemainingInBlock;
    nextStimOnFrame = 0;
    for (long stim = 0; stim < numRFStim; stim++) {
        long stepIndex, centerIndex, offsetIndex;
        if (stim > lastValidRFStim) {
            RFSD0.listType = RFSD1.listType = kBackPadding;
            [self randomIndices:numSteps step:&stepIndex center:&centerIndex offset:&offsetIndex];
        }
        else if (stim < numLeadStim) {
            RFSD0.listType = RFSD1.listType = kFrontPadding;
            [self randomIndices:numSteps step:&stepIndex center:&centerIndex offset:&offsetIndex];
        }
        else {
            RFSD0.listType = RFSD1.listType = kValidStim;
            long stimIndex = rand() % localStimRemaining;
            BOOL doneFlag = NO;
            stepIndex = 0;
            do {
                centerIndex = kNoStim;
                do {
                    offsetIndex = kNoStim;
                    do {
                        if (localDone[stepIndex][centerIndex][offsetIndex] <= localBlocksDone) {
                            doneFlag = --stimIndex < 0;
                        }
                        offsetIndex += (doneFlag) ? 0 : 1;
                    } while (offsetIndex < kNumStimTypes && !doneFlag);
                    centerIndex += (doneFlag) ? 0 : 1;
                } while (centerIndex < kNumStimTypes && !doneFlag);
                stepIndex += (doneFlag) ? 0 : 1;
            } while (stepIndex < numSteps * 2 + 1 && !doneFlag);
            if (stepIndex >= numSteps * 2 + 1 && centerIndex >= kNumStimTypes && offsetIndex >= kNumStimTypes) {
                NSLog(@"Error in makeStimLists");
            }
            // update our doneTable
            localDone[stepIndex][centerIndex][offsetIndex]++;
            if (--localStimRemaining <= 0) {
                localBlocksDone++;
                localStimRemaining = task.pBS->stimPerBlock;
            }
        }
        for (LocType loc = kRFGabor0; loc <= kRFGabor1; loc++) {
            StimDesc *pSD = (loc == kRFGabor0) ? &RFSD0 : &RFSD1;
            pSD->stimType = (loc == kRFGabor0) ? centerIndex : offsetIndex;
            pSD->azimuthDeg = task.pBS->azimuthDeg[(loc == kRFGabor0) ? 0 : stepIndex];
            pSD->elevationDeg = task.pBS->elevationDeg[(loc == kRFGabor0) ? 0 : stepIndex];
            pSD->offsetDeg = task.pBS->offsetsDeg[(loc == kRFGabor0) ? 0 : stepIndex];
            pSD->directionDeg = (pSD->stimType != kNullStim) ? prefDirDeg : nonPrefDirDeg;
            pSD->contrast = (self.trial.instructTrial || pSD->stimType == kNoStim) ? 0.0 : 1.0;
            pSD->stepIndex = stepIndex;
            pSD->centerIndex = centerIndex;
            pSD->offsetIndex = offsetIndex;
            pSD->stimLoc = loc;
            pSD->stimIndex = stim;
            pSD->stimOnFrame = nextStimOnFrame;
            pSD->stimOffFrame = nextStimOnFrame + MAX(stimDurFrames, 1);
            pSD->frameRateHz = frameRateHz;
            NSMutableArray *theStimList = (loc == kRFGabor0) ? RFStimList0 : RFStimList1;
            [theStimList addObject:[NSValue valueWithBytes:pSD objCType:@encode(StimDesc)]];
        }
        nextStimOnFrame += stimDurFrames + interstimDurFrames;
   }
    task.trial = self.trial;
}

- (void)randomIndices:(long)numSteps step:(long *)pStep center:(long *)pCenter offset:(long *)pOffset;
{
    long stim = rand() % (numSteps * 7 + 3);
    if (stim < 3) {                         // step 0, center only
        *pStep = 0;
        *pCenter = stim;
        *pOffset = kNoStim;
    }
    else if (stim < numSteps * 6 + 3) {     // steps with pref & null at offsets
        *pStep = (stim - 3) / 6 + 1;
        *pCenter = kNullStim + ((stim - 3) % 6) / 3;
        *pOffset = ((stim - 3) % 6) % 3;
    }
    else {                                  // steps for mapping, pref only
        *pStep = stim - (numSteps * 6 + 3) + (numSteps + 1);
        *pCenter = kNoStim;
        *pOffset = kPrefStim;
    }
}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    [self.gabors makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    _fixSpot = nil;
    _gabors = nil;
}

- (void)reset;
{
    long step;
    
    for (step = 0; step < kMaxOffsets; step++) {
        for (long centerType = kNoStim; centerType < kNumStimTypes; centerType++) {
            for (long offsetType = kNoStim; offsetType < kNumStimTypes; offsetType++) {
                blocksDone[step][centerType][offsetType] = 0;              // enable all combinations
            }
        }
    }
    // We need to block out disallowed stimuli. We start with the central RF location (step 0), where we
    // only display the isolated P, N and 0 stimuli. Disable the offset P and N presentations
    for (long centerType = kNoStim; centerType < kNumStimTypes; centerType++) {
        for (long offsetType = kNullStim; offsetType < kNumStimTypes; offsetType++) {
            blocksDone[0][centerType][offsetType] = SHRT_MAX;               // disable all combinations
        }
    }
    // For the remaining steps, disable the isolated B, P and N presentations at the center (which are handled above)
    long numSteps = [[NSUserDefaults standardUserDefaults] integerForKey:kMTDNumStepsKey];
    for (step = 1; step < numSteps + 1; step++) {
        for (long centerType = kNoStim; centerType < kNumStimTypes; centerType++) {
            blocksDone[step][centerType][kNoStim] = SHRT_MAX;               // disable all combinations
        }
    }
    // Disable everything except the offet P for the mirror image steps
    for (; step < 2 * numSteps + 1; step++) {
        for (long centerType = kNoStim; centerType < kNumStimTypes; centerType++) {
            for (long offsetType = kNoStim; offsetType < kNumStimTypes; offsetType++) {
                blocksDone[step][centerType][offsetType] = SHRT_MAX;        // fist disable all
            }
        }
        blocksDone[step][kNoStim][kPrefStim] = 0;                           // then enable the solo pref
    }
    task.pBS->instructDone = task.pBS->blocksDone = 0;
    task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock = numSteps * 7 + 3;
    [self setGaborSpatialSettings];
    LLGabor *gabor = self.gabors[kRFGabor0];
    task.gaborConfigTextField.stringValue =
        [NSString stringWithFormat:@"Gabor eccentricity %.1f, sigma %.2f spatial freq %.1f cpd",
         sqrtf(gabor.azimuthDeg * gabor.azimuthDeg + gabor.elevationDeg * gabor.elevationDeg),
         gabor.sigmaDeg, gabor.spatialFreqCPD];

}

- (void)setGaborSpatialSettings;
{
    float aziDeg = [task.defaults floatForKey:kMTDRFAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTDRFElevationDegKey];
    float eccDeg = (float)sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sigmaPerDeg = [task.defaults floatForKey:kMTDSigmaPerDegKey];
    float cyclesPerSigma = [task.defaults floatForKey:kMTDCyclesPerSigmaKey];
    for (long g = kRFGabor0; g <= kRFGabor1; g++) {
        LLGabor *gabor = self.gabors[g];
        gabor.azimuthDeg = aziDeg;
        gabor.elevationDeg = eleDeg;
        gabor.sigmaDeg = eccDeg * sigmaPerDeg;
        gabor.radiusDeg = gabor.sigmaDeg * 1.5;
        gabor.spatialFreqCPD = cyclesPerSigma / gabor.sigmaDeg;
    }
}

- (void)showOffsets;
{
    BOOL success = YES;
    
    if (self.targetOn) {
        return;
    }
    float stimDurS = 2.5;
    float frameRateHz = task.stimController.frameRateHz;
    // The task gabor is used to flag then end of the entire sequence, set its duration appropriately
    LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
    stimParams.onFrame = 0;
    stimParams.offFrame = stimDurS * frameRateHz;
    stimParams.azimuthDeg = [task.defaults floatForKey:kMTDTaskAzimuthDegKey];
    stimParams.elevationDeg = [task.defaults floatForKey:kMTDTaskElevationDegKey];
    stimParams.directionDeg = [task.defaults floatForKey:@"MTD0GaborDirectionDeg"];
    stimParams.contrast = 1.0;
    [self.gabors[kTaskGabor] setStimSequence:[NSMutableArray arrayWithObject:stimParams]];
    // The center stimulus will be displayed in its position
    float dirDeg = [task.defaults floatForKey:@"MTDGaborDirectionDeg"];
    stimParams.azimuthDeg = [task.defaults floatForKey:kMTDRFAzimuthDegKey];
    stimParams.elevationDeg = [task.defaults floatForKey:kMTDRFElevationDegKey];
    stimParams.directionDeg = dirDeg;
    [self.gabors[kRFGabor0] setStimSequence:[NSMutableArray arrayWithObject:stimParams]];
    // The offset gabor will cycle through each off the offset positions
    NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
    StimDesc stimDesc;
    stimDesc.stimLoc = kRFGabor1;
    long numDisplayOffsets = [task.defaults integerForKey:kMTDNumStepsKey] * 2;     // we won't display the 0 offset (RF center)
    long offFrame = stimParams.offFrame;
    for (long frame = 0; frame < offFrame; frame++) {
        stimParams = [[LLVisualStimParams alloc] init];
        stimParams.onFrame = frame;
        stimParams.offFrame = frame + 1;
        stimParams.directionDeg = dirDeg;
        stimParams.contrast = 1.0;
        long stepIndex = (frame % numDisplayOffsets) + 1;
        stimParams.azimuthDeg = task.blockStatus.azimuthDeg[stepIndex];
        stimParams.elevationDeg = task.blockStatus.elevationDeg[stepIndex];
        [gaborStimList addObject:stimParams];
    }
    [self.gabors[kRFGabor1] setStimSequence:gaborStimList];
    if (success) {
        self.targetOn = YES;
        [task.stimController atomicEnable:self.gabors photodiodeFrame:0];
    }
}

- (void)startStimuli;
{
    StimDesc stimDesc;
    long diodeDelayMS = -1;
    StimDesc *pCurrentStimDesc[kNumLocations] = {&RFStimDesc0, &RFStimDesc1, &taskStimDesc};
    NSArray *stimLists[kNumLocations] = {RFStimList0, RFStimList1, taskStimList};

    if (!self.stimulusOn) {
        self.firstFrame = self.lastOffFrame = self.lastOnFrame = -1;
        self.stimFrame = currentTaskIndex = currentRFIndex = 0;
        self.stimulusOn = YES;
        self.abortStimuli = NO;
        [self setGaborSpatialSettings];
        for (long g = kRFGabor0; g < kNumLocations; g++) {
            [stimLists[g][0] getValue:pCurrentStimDesc[g]];
            LLGabor *gabor = self.gabors[g];
            NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
            for (id entry in stimLists[g]) {
                [entry getValue:&stimDesc];
                LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
                stimParams.onFrame = stimDesc.stimOnFrame;
                stimParams.offFrame = stimDesc.stimOffFrame;
                stimParams.azimuthDeg = stimDesc.azimuthDeg;
                stimParams.elevationDeg = stimDesc.elevationDeg;
                stimParams.directionDeg = stimDesc.directionDeg;
                stimParams.contrast = stimDesc.contrast;
                stimParams.spatialPhaseDeg = 0;             // always start from 0 spatial phase
                [gaborStimList addObject:stimParams];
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
        NSArray *names = [NSArray arrayWithObjects:@"azimuth", @"elevation", @"temporalFreq", @"orientation",
                                            @"spatialFreq", @"radius", @"sigma", nil];
        float data[] = {[task.defaults floatForKey:kMTDRFAzimuthDegKey], [task.defaults floatForKey:kMTDRFElevationDegKey],
            [task.defaults floatForKey:@"MTDGaborTemporalFreqHz"], [task.defaults floatForKey:@"MTDGaborDirectionDeg"],
            [task.defaults floatForKey:@"MTDGaborSpatialFreqCPD"], [task.defaults floatForKey:@"MTDGaborRadiusDeg"],
            [task.defaults floatForKey:kMTDGaborSigmaDegKey]};
        [task.digitalOut outputEventNames:names withData:data];
        [task.stimController atomicEnable:self.gabors photodiodeFrame:0];
    }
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
            blocksDone[stimDesc.stepIndex][stimDesc.centerIndex][stimDesc.offsetIndex]++;
            if (--task.pBS->stimRemainingInBlock <= 0) {
                task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock;
                if (++task.pBS->blocksDone >= task.pBS->blockLimit) {
                    task.mode = kTaskStopping;
                }
            }
        }
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
