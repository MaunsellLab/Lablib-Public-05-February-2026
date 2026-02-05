/*
MTSStimuli.m
Stimulus generation for MTSigma
March 29, 2003 JHRM
*/

#import "MTS.h"
#import "MTSigma.h"
#import "MTSStimuli.h"
#import "MTSUtilities.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLVisualStimParams.h>

#define kMTSWholeDriftCyclesKey @"MTSWholeDriftCycles"
#define kStimulusMonitorID      @"MTSigma Stimulus"
#define kRandomTaskStim         (rand() % kNumDir)
#define kRandomVisTaskStim      (kPrefDir + (rand() % (kNumDir - 1)))

typedef struct StimIndexSet {
    unsigned short RF0[2];
    unsigned short RF1[2];
} StimIndexSet;

@interface MTSStimuli()

@end

@implementation MTSStimuli
{
    BOOL abortStimuli;
    long lastOffFrame;
    long lastOnFrame;
    long stimFrame;
    BOOL stimSequenceUnderway;
    BOOL stimulusOn;
    TrialDesc trial;
    
    long            currentRFIndex;
    long            currentTaskIndex;
    long            blocksDone[kNumRFLoc][kNumRFDir][kMaxContrasts];
    unsigned short  nextRFStimIndex;
    StimDesc        taskStimDesc;
    NSMutableArray  *taskStimList;
    StimDesc        RFStimDesc;
    NSMutableArray  *RFStimList;
}
- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)displayTarget;
{
    StimDesc stimDesc;
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTSTargetDisplayMSKey];
    
    if (targetOnMS <= 0 || stimulusOn || self.targetOn) {
        return;
    }
    for (id entry in taskStimList) {
        [entry getValue:&stimDesc];
        if (stimDesc.stimType != kTargetStim) {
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
        LLGabor *gabor = _taskGabor;
        [gabor setStimSequence:gaborStimList];
        self.targetOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObject:gabor] photodiodeFrame:0];
        break;
    }
}

- (void)dumpStimList:(NSArray *)stimList title:(NSString *)title;
{
    StimDesc stimDesc;
    NSString *stimTypes[] = { @"pref", @"null", @"none"};
    NSString *listTypes[] = {@"   nil", @" valid", @"target", @"frtPad", @"bckPad"};

    NSLog(@"\n%@", title);
    NSLog(@"      dir   on  off   type dir  cont cIndex");
    for (long index = 0; index < stimList.count; index++) {
        [stimList[index] getValue:&stimDesc];
        NSString *typeString = (stimDesc.locType == kTaskLoc) ? stimTypes[stimDesc.stimType] : @"  RF";
        NSLog(@"%3ld  %@%5ld%5ld %@ %3.0f %5.2f   %2hd",
              index, typeString, stimDesc.stimOnFrame, stimDesc.stimOffFrame,
              listTypes[stimDesc.stimType], stimDesc.directionDeg, stimDesc.contrast,
              stimDesc.contrastIndex);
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
                    [MTSUtilities stringForStimDescEntry:taskStimList entryIndex:index trialDesc:trial]];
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
    float respHz[2] = {100.0 - kSpontRateHz, 100.0 / 2.0 - kSpontRateHz};
    float slope[2] = {15.0, 10.0};
    float rfFactor[2] = {1.0, 0.5};

    // First check whether we are in the optional target display at the end of a trial
    if (self.targetOn) {
        for (long index = 0; index < states.count; index++) {
            if (stimuli[index] == _taskGabor) {
                long stimState = ((NSNumber *)states[index]).longValue;
                if (stimState & kStimOff) {
                    self.targetOn = NO;
                    break;
                }
            }
        }
        return;
    }
    if (!stimulusOn) {
        return;
    }
    if (stimFrame == 0) {
        [self.monitor reset];
        stimSequenceUnderway = YES;
        if ([task.dataController syntheticPhotodiode]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else if (stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        if (stimuli[index] == _taskGabor) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                lastOffFrame = stimFrame;
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                [task.digitalOut outputEventName:@"stimulusOff" withData:currentTaskIndex];
                if (++currentTaskIndex < taskStimList.count) {
                    [taskStimList[currentTaskIndex] getValue:&taskStimDesc];
                }
                // If there was no target (catch trial), we nevertheless need to set a valid targetOnFrame time (now)
                // because the behaveMonitor won't recognize that the trial has ended. The MTSStimulate state monitors
                // targetOnFrame and will advance to endTrial on catch trials.
                else {
                    if (self.targetOnFrame < 0) {
                        self.targetOnFrame = stimFrame;
                    }
                    stimSequenceUnderway = stimulusOn = NO;
                }
            }
            if (stimState & kStimOn) {
                lastOnFrame = stimFrame;
                [task.digitalOut outputEventName:@"stimulusOn" withData:currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentTaskIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                taskStimDesc.frameRendered = stimFrame;
                [task.dataDoc putEvent:@"stimDesc" withData:&taskStimDesc];
                if (taskStimDesc.stimType == kTargetStim && self.targetOnFrame < 0) {
                    self.targetOnFrame = stimFrame;
                    [task.behaveMonitor markTargetOn];
                    [task.digitalOut outputEventName:@"targetOn" withData:currentTaskIndex];
                    [task.dataDoc putEvent:@"targetOn"];
               }
            }
        }
        if (stimuli[index] == _RFGabor) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentRFIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                if (++currentRFIndex < RFStimList.count) {
                    [RFStimList[currentRFIndex] getValue:&RFStimDesc];
                }
                // update fake monkey
                [task.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
            }
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentRFIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                RFStimDesc.frameRendered = stimFrame;
                [task.dataDoc putEvent:@"stimDesc" withData:&RFStimDesc];
                // update fake monkey
                float rateHz = kSpontRateHz + (respHz[RFStimDesc.dirType] *
                            (2.0 / (1.0 + exp(-RFStimDesc.contrast * slope[RFStimDesc.locType])) - 1.0)) *
                            rfFactor[RFStimDesc.locType];
                [task.synthDataDevice setSpikeRateHz:rateHz channel:0];
            }
        }
    }
    if (abortStimuli) {
        [task.stimController disable:[NSArray arrayWithObjects:_taskGabor, _RFGabor, nil]];
        stimSequenceUnderway = stimulusOn = NO;
    }
    stimFrame++;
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
    RFStimList = [[NSMutableArray alloc] init];
    stimulusOn = NO;
    // Create and initialize the visual stimuli
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    for (LocType g = 0; g < 2; g++) {
        stimDesc.renderLayer = 2 - g;               // MUST set kGabor0 in front of kGabor1
        LLGabor *theGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
        theGabor.achromatic = YES;
        if (g == 0) {
            [theGabor bindValuesToKeysWithPrefix:@"MTS"];
            _RFGabor = theGabor;
        }
        else {
            [theGabor bindValuesToKeysWithPrefix:@"MTS0"];
            _taskGabor = theGabor;
        }
    }
    stimDesc.type = kFixTarget;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"MTS"];
    return self;
}

- (void)insertInList:(NSMutableArray *)list atIndex:(long)index stimType:(StimType)stimType
                        taskStimType:(DirType)dirType contrast:(float)contrast;
{
    StimDesc stimDesc;

    stimDesc.stimType = stimType;
    stimDesc.dirType = dirType;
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
    StimType stimType;
    StimDesc stimDesc;
    
    // Task Stim List
    // We need to set targetOnFrame to -1 here, and not in startStimulus because we use it to flag fix-only trials
    // where the animal broke fixation before getting through the fixation period (in which we never reach startStimulus).
    self.targetOnFrame = -1;
    [taskStimList removeAllObjects];                           // clear the stimLists in prep for loading
    trial = task.trial;                                   // save for presetting and tallying
    
    // Start the taskStimList with a random visible base stimulus, followed by random stimuli
    [self insertInList:taskStimList atIndex:-1 stimType:kFrontPadding taskStimType:kRandomVisTaskStim contrast:1.0];
    if (trial.catchTrial) {
        while (taskStimList.count < trial.numTaskStim) {
            [self insertInList:taskStimList atIndex:-1  stimType:kValidStim taskStimType:kRandomTaskStim
                      contrast:1.0];
        }
    }
    else {
        BOOL allVisible = [task.defaults boolForKey:kMTSAllVisibleKey];
        while (taskStimList.count < trial.targetIndex) {
            // The monkey was not liking having 1/3 task stimuli invisible, so we've titrated that down.
            DirType theType = ((rand() % 5) == 0 && !allVisible) ? kNoDir : kRandomVisTaskStim;
            [self insertInList:taskStimList atIndex:-1  stimType:kValidStim taskStimType:theType contrast:1.0];
        }
        // Load the target stimulus, using a randomly selected base direction
        if (trial.targetIndex < trial.numTaskStim) {
            [self insertInList:taskStimList atIndex:-1 stimType:kTargetStim taskStimType:kRandomVisTaskStim contrast:1.0];
        }
    }
    // Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.
    stimType = ([task.defaults boolForKey:kMTSChangePersistsKey]) ? kTargetStim : kBackPadding;
    while (taskStimList.count < trial.numTaskStim) {
        [self insertInList:taskStimList atIndex:-1 stimType:stimType taskStimType:kRandomVisTaskStim contrast:1.0];
    }
    // Force stimuli to drift for an integer number of stimulus cycles
    long stimDurMS = [task.defaults integerForKey:kMTSStimDurationMSKey];
    float frameRateHz = task.stimController.frameRateHz;
    long stimDurFrames = stimDurMS / 1000.0 * frameRateHz;
    float temporalFreqHz = ((LLGabor *)_taskGabor).temporalFreqHz;
    if (temporalFreqHz > 0 && [task.defaults boolForKey:kMTSWholeDriftCyclesKey]) {
        float framedStimDurMS = stimDurFrames / frameRateHz * 1000.0;   // stimDur rounded to integer frames
        float temporalPeriodMS = 1000.0 / temporalFreqHz;
        temporalPeriodMS = framedStimDurMS / MAX(1, round(framedStimDurMS / temporalPeriodMS));
        ((LLGabor *)_taskGabor).temporalFreqHz = 1000.0 / temporalPeriodMS;
    }
    // Now the list is complete.  We make a pass through the list loading the stimulus presention frames and the
    // stimulus directions.  At the same time, for instruction trials we set all the uncued stimuli to kNull, so
    // nothing will appear in those locations.
    float baseDirectionDeg = [task.defaults floatForKey:@"MTS0GaborDirectionDeg"];
    long nextStimOnFrame = 0;
    float targetDirectionDeg = -1;
    // preload the locations for the gabors
    long interStimFrames = [task.defaults integerForKey:kMTSInterstimMSKey] / 1000.0 * frameRateHz;
    long interJitterTauMS = [task.defaults integerForKey:kMTSInterstimJitterTauMSKey];
    float aziDeg = [task.defaults floatForKey:kMTSTaskAzimuthDegKey];
    float eleDeg = [task.defaults floatForKey:kMTSTaskElevationDegKey];
    DirType targetDirType = kPrefDir;
    for (long stim = 0; stim < taskStimList.count; stim++) {
        [taskStimList[stim] getValue:&stimDesc];
        stimDesc.locType = kTaskLoc;
        stimDesc.azimuthDeg = aziDeg;
        stimDesc.elevationDeg = eleDeg;
        stimDesc.directionDeg = (stimDesc.dirType == kNonPrefDir) ? baseDirectionDeg + 180.0 : baseDirectionDeg;
        if (stimDesc.stimType == kTargetStim) {
            if (targetDirectionDeg == -1) {        // save first target values in case change persists
                targetDirectionDeg = stimDesc.directionDeg + trial.directionChangeDeg;
                targetDirType = stimDesc.dirType;
                trial.targetOnTimeMS = nextStimOnFrame * 1000.0 / task.stimController.frameRateHz;
            }
            stimDesc.directionDeg = targetDirectionDeg;
            stimDesc.dirType = targetDirType;
        }
        stimDesc.directionDeg += (stimDesc.directionDeg >= 0.0) ? 0.0 : 360.0;
        stimDesc.directionDeg -= (stimDesc.directionDeg < 360.0) ? 0.0 : 360.0;
        // set the on and off frames
        stimDesc.stimOnFrame = nextStimOnFrame;
        stimDesc.stimOffFrame = stimDesc.stimOnFrame + MAX(1, stimDurFrames);
        stimDesc.stimIndex = stim;
        long jitteredFrames;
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
    [RFStimList removeAllObjects];
    long RFStimMS = [task.defaults integerForKey:kMTSRFStimDurMSKey];
    long RFInterstimMS = [task.defaults integerForKey:kMTSRFInterstimDurMSKey];
    float prefDirDeg = [task.defaults floatForKey:kMTSPrefDirDegKey];
    float nonPrefDirDeg = [task.defaults floatForKey:kMTSNonPrefDirDegKey];
    stimDurFrames = RFStimMS / 1000.0 * frameRateHz;
    long interstimDurFrames = RFInterstimMS / 1000.0 * frameRateHz;
    long numRFStim = MAX(1, (trial.targetOnTimeMS + task.behaveMonitor.reactMS) / (RFStimMS + RFInterstimMS));
    long lastValidRFStim = (trial.targetOnTimeMS - RFStimMS) / (RFStimMS + RFInterstimMS);
    long numLeadStim = ceil([task.defaults integerForKey:kMTSRFStimLeadMSKey] / ((float)RFStimMS + RFInterstimMS));

    // Make local copies of critical counts that we will use to construct the stimulus lists
    long localDone[kNumRFLoc][kNumRFDir][kMaxContrasts];
    for (LocType loc = kRFCenterLoc; loc < kNumRFLoc; loc++) {
        for (DirType dir = kPrefDir; dir < kNumRFDir; dir++) {
            for (long cIndex = 0; cIndex < task.pBS->numContrasts; cIndex++) {
                localDone[loc][dir][cIndex] = blocksDone[loc][dir][cIndex];
            }
        }
    }
    long localBlocksDone = task.pBS->blocksDone;
    long localStimRemaining = task.pBS->stimRemainingInBlock;
    nextStimOnFrame = 0;
    StimDesc RFSD;
    for (long stim = 0; stim < numRFStim; stim++) {
        if (stim > lastValidRFStim) {
            [self randomRFStim:(StimDesc *)&RFSD stimType:(StimType)kBackPadding];
        }
        else if (stim < numLeadStim) {
            [self randomRFStim:(StimDesc *)&RFSD stimType:(StimType)kFrontPadding];
        }
        else {
            RFSD.stimType = kValidStim;
            long stimIndex = rand() % localStimRemaining;           // pick one of the remaining stimuli
            BOOL doneFlag = NO;                                     // flag for selection completed
            DirType dir;
            LocType loc;
            long cIndex;
            loc = kRFCenterLoc;
            do {
                dir = kPrefDir;
                do {
                    cIndex = 0;
                    do {
                        if (localDone[loc][dir][cIndex] <= localBlocksDone) {
                            doneFlag = --stimIndex < 0;             // flag whether this us the selected undone one
                        }
                        cIndex += (doneFlag) ? 0 : 1;               // advance if we're not done
                    } while (cIndex < task.pBS->numContrasts && !doneFlag);
                    dir += (doneFlag) ? 0 : 1;
                } while (dir < kNumRFDir && !doneFlag);
                loc += (doneFlag) ? 0 : 1;
            } while (loc < kNumRFLoc && !doneFlag);
            if (cIndex >= task.pBS->numContrasts && dir >= kNumRFDir && loc >= kNumRFLoc) {
                NSLog(@"Error in makeStimLists");
                return;
            }
            // update our doneTable
            localDone[loc][dir][cIndex]++;
            if (--localStimRemaining <= 0) {
                localBlocksDone++;
                localStimRemaining = task.pBS->stimPerBlock;
            }
            RFSD.locType = loc;
            RFSD.dirType = dir;
            RFSD.contrastIndex = cIndex;
        }
        RFSD.azimuthDeg = task.pBS->azimuthDeg[RFSD.locType];
        RFSD.elevationDeg = task.pBS->elevationDeg[RFSD.locType];
        RFSD.contrast = (trial.instructTrial || RFSD.dirType == kNoDir) ? 0.0 : task.pBS->contrasts[RFSD.contrastIndex];
        RFSD.directionDeg = (RFSD.dirType != kNonPrefDir) ? prefDirDeg : nonPrefDirDeg;
        RFSD.stimOnFrame = nextStimOnFrame;
        RFSD.stimOffFrame = nextStimOnFrame + MAX(stimDurFrames, 1);
        RFSD.frameRateHz = frameRateHz;
        [RFStimList addObject:[NSValue valueWithBytes:&RFSD objCType:@encode(StimDesc)]];
        nextStimOnFrame += stimDurFrames + interstimDurFrames;
    }
    task.trial = trial;
}

// assign random values to RF padding stimuli;
- (void)randomRFStim:(StimDesc *)pSD stimType:(StimType)stimType;
{
    pSD->stimType = stimType;
    pSD->locType = rand() % kNumRFLoc;
    pSD->dirType = rand() % kNumRFDir;
    pSD->contrastIndex = rand() % task.pBS->numContrasts;
}

//- (void)randomIndices:(long)numSteps step:(long *)pStep center:(long *)pCenter offset:(long *)pOffset;
//{
//    long stim = rand() % (numSteps * 7 + 3);
//    if (stim < 3) {                         // step 0, center only
//        *pStep = 0;
//        *pCenter = stim;
//        *pOffset = kNoStim;
//    }
//    else if (stim < numSteps * 6 + 3) {     // steps with pref & null at offsets
//        *pStep = (stim - 3) / 6 + 1;
//        *pCenter = kNonPrefStim + ((stim - 3) % 6) / 3;
//        *pOffset = ((stim - 3) % 6) % 3;
//    }
//    else {                                  // steps for mapping, pref only
//        *pStep = stim - (numSteps * 6 + 3) + (numSteps + 1);
//        *pCenter = kNoStim;
//        *pOffset = kPrefStim;
//    }
//}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    [self.taskGabor unbindValues];
    [self.RFGabor unbindValues];
    _fixSpot = nil;
    _taskGabor = nil;
    _RFGabor = nil;
}

- (void)reset;
{
    for (LocType loc = kRFCenterLoc; loc < kNumRFLoc; loc++) {
        for (DirType dir = kPrefDir; dir < kNumRFDir; dir++) {
            for (long cIndex = 0; cIndex < task.pBS->numContrasts; cIndex++) {
                blocksDone[loc][dir][cIndex] = 0;
            }
        }
    }
    task.pBS->instructDone = task.pBS->blocksDone = 0;
    task.pBS->stimRemainingInBlock = task.pBS->stimPerBlock = kNumRFLoc * kNumRFDir * task.pBS->numContrasts;
    [self setGaborSpatialSettings];
    LLGabor *gabor = _RFGabor;
    task.gaborConfigTextField.stringValue =
        [NSString stringWithFormat:@"Gabor eccentricity %.1f, sigma %.2f spatial freq %.1f cpd",
         sqrtf(gabor.azimuthDeg * gabor.azimuthDeg + gabor.elevationDeg * gabor.elevationDeg),
         gabor.sigmaDeg, gabor.spatialFreqCPD];

}

- (void)setGaborSpatialSettings;
{
    float aziDeg = [task.defaults floatForKey:kMTSRFCentAziDegKey];
    float eleDeg = [task.defaults floatForKey:kMTSRFCentEleDegKey];
    float eccDeg = (float)sqrtf(aziDeg * aziDeg + eleDeg * eleDeg);
    float sigmaPerDeg = [task.defaults floatForKey:kMTSSigmaPerDegKey];
    float cyclesPerSigma = [task.defaults floatForKey:kMTSCyclesPerSigmaKey];
    [_RFGabor directSetAzimuthDeg:aziDeg elevationDeg:eleDeg];
    [_taskGabor directSetAzimuthDeg:aziDeg elevationDeg:eleDeg];
    [_RFGabor directSetSigmaDeg:eccDeg * sigmaPerDeg];
    [_RFGabor directSetRadiusDeg:eccDeg * _RFGabor.sigmaDeg * 1.5];
    [_RFGabor directSetSpatialFreqCPD:cyclesPerSigma / _RFGabor.sigmaDeg];
}

- (void)showOffsets;
{
    if (self.targetOn) {
        return;
    }
    // The task gabor is used to flag then end of the entire sequence, set its duration appropriately
    LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
    stimParams.onFrame = 0;
    float stimDurS = 2.5;
    stimParams.offFrame = stimDurS * task.stimController.frameRateHz;
    stimParams.azimuthDeg = [task.defaults floatForKey:kMTSTaskAzimuthDegKey];
    stimParams.elevationDeg = [task.defaults floatForKey:kMTSTaskElevationDegKey];
    stimParams.directionDeg = [task.defaults floatForKey:@"MTS0GaborDirectionDeg"];
    stimParams.contrast = 1.0;
    [_taskGabor setStimSequence:[NSMutableArray arrayWithObject:stimParams]];
        
    // display center stimulus as preferred direction
    stimParams.azimuthDeg = task.pBS->azimuthDeg[kRFCenterLoc];
    stimParams.elevationDeg = task.pBS->elevationDeg[kRFCenterLoc];
    stimParams.directionDeg =  task.pBS->dirDeg[kPrefDir];
    [_RFGabor setStimSequence:[NSMutableArray arrayWithObject:stimParams]];
    
    // display surround stimulus as non-preferred direction
    stimParams.azimuthDeg = task.pBS->azimuthDeg[kRFPeriphLoc];
    stimParams.elevationDeg = task.pBS->elevationDeg[kRFPeriphLoc];
    stimParams.directionDeg = task.pBS->dirDeg[kNonPrefDir];
    stimParams.temporalFreqHz = [task.defaults floatForKey:@"MTSGaborTemporalFreqHz"];
    // we need a new, temporary Gabor for the periphery of the RF
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 2};
    LLGabor *periphGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    periphGabor.achromatic = YES;
    [periphGabor bindValuesToKeysWithPrefix:@"MTS"];
    periphGabor.sigmaDeg = _RFGabor.sigmaDeg;
    periphGabor.radiusDeg = _RFGabor.radiusDeg;
    periphGabor.spatialFreqCPD = _RFGabor.spatialFreqCPD;
    [periphGabor setStimSequence:[NSMutableArray arrayWithObject:stimParams]];

    // Start the sequent
    self.targetOn = YES;
    [task.stimController atomicEnable:[NSArray arrayWithObjects:_taskGabor, _RFGabor, periphGabor, nil]
                      photodiodeFrame:0];
}

- (void)startStimuli;
{
    StimDesc stimDesc;
    long diodeDelayMS = -1;
    StimDesc *pCurrentStimDesc[2] = {&taskStimDesc, &RFStimDesc};
    NSArray *stimLists[2] = {taskStimList, RFStimList};

    if (!stimulusOn) {
        lastOffFrame = lastOnFrame = -1;
        stimFrame = currentTaskIndex = currentRFIndex = 0;
        stimulusOn = YES;
        abortStimuli = NO;
        [self setGaborSpatialSettings];
        for (long g = 0; g < 2; g++) {
            [stimLists[g][0] getValue:pCurrentStimDesc[g]];
            LLGabor *gabor = (g == 0) ? _taskGabor : _RFGabor;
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
                if (g == kTaskLoc && !task.trial.catchTrial && diodeDelayMS < 0 &&
                                                                    stimDesc.stimType == kTargetStim)  {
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
        NSArray *names = [NSArray arrayWithObjects:@"azimuth", @"elevation", @"orientation", @"azimuth", @"elevation",
                          @"orientation", @"temporalFreq", @"orientation", @"spatialFreq", @"radius", @"sigma", nil];
        float data[] = {task.pBS->azimuthDeg[kRFCenterLoc], task.pBS->elevationDeg[kRFCenterLoc],
            task.pBS->dirDeg[kPrefDir], task.pBS->azimuthDeg[kRFPeriphLoc], task.pBS->elevationDeg[kRFPeriphLoc],
            task.pBS->dirDeg[kNonPrefDir], [task.defaults floatForKey:@"MTSGaborTemporalFreqHz"],
            [task.defaults floatForKey:@"MTSGaborSpatialFreqCPD"], [task.defaults floatForKey:@"MTSGaborRadiusDeg"],
            [task.defaults floatForKey:kMTSGaborSigmaDegKey]};
        [task.digitalOut outputEventNames:names withData:data];
        [task.stimController atomicEnable:[NSArray arrayWithObjects:_taskGabor, _RFGabor, nil] photodiodeFrame:0];
    }
}

// Stop displaying all stimuli, including fix spot
- (void)stopAllStimuli;
{
    [task.stimController disable:[NSArray arrayWithObject:self.fixSpot]];
    if (stimulusOn) {
        abortStimuli = YES;
        while (stimulusOn) {};
    }
}

// The valid stimuli in RFStimList0 and RFStimList1 are synchronous, so we only need to look at one list
- (void)tallyStimuli;
{
    StimDesc stimDesc;

    for (id entry in RFStimList) {
        [entry getValue:&stimDesc];
    if ((stimDesc.locType == kRFCenterLoc || stimDesc.locType == kRFPeriphLoc) && stimDesc.stimType == kValidStim) {
            blocksDone[stimDesc.locType][stimDesc.dirType][stimDesc.contrastIndex]++;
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
