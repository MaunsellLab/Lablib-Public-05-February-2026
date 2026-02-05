/*
MTCStimuli.m
Stimulus generation for MTCAN
March 29, 2003 JHRM
*/

#import "MTC.h"
#import "MTCAN.h"
#import "MTCStimuli.h"
#import "MTCUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLVisualStimParams.h>

#define kStimulusMonitorID      @"MTCAN Stimulus"
#define kMTCWholeDriftCyclesKey @"MTCWholeDriftCycles"
StimDesc    activeStimDesc;
long        stimSequence[kStimPerLocation];

@interface MTCStimuli()

@property long          currentStimIndex;
@property long          lastOffFrame;
@property long          lastOnFrame;
@property TrialDesc     trial;

@end

@implementation MTCStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)displayTarget;
{
    StimDesc stimDesc;
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTCTargetDisplayMSKey];
    
    if (targetOnMS <= 0 || self.stimulusOn || self.targetOn) {
        return;
    }
    LLGabor *gabor = self.taskGabors[self.trial.targetLoc];
    for (id entry in self.stimList) {
        [entry getValue:&stimDesc];
        if (stimDesc.listTypes[self.trial.targetLoc] != kTargetStim) {
            continue;
        }
        LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
        stimParams.onFrame = 0;
        stimParams.offFrame = targetOnMS / 1000.0 * task.stimController.frameRateHz;
        stimParams.azimuthDeg = stimDesc.azimuthDeg[self.trial.targetLoc];
        stimParams.elevationDeg = stimDesc.elevationDeg[self.trial.targetLoc];
        stimParams.directionDeg = stimDesc.directionsDeg[self.trial.targetLoc];
        stimParams.contrast = stimDesc.contrasts[self.trial.targetLoc];
        stimParams.temporalFreqHz = NAN;
        NSMutableArray *gaborStimList = [NSMutableArray arrayWithObject:stimParams];
        [gabor setStimSequence:gaborStimList];
        self.targetOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObject:gabor] photodiodeFrame:0];
        break;
    }
}

- (void)dumpStimList;
{
    StimDesc stimDesc;
    NSString *stimTypes[] = {@"none", @"null", @"pref"};
    NSString *listTypes[] = {@"nil", @"valid", @"target", @"frontPad", @"backPad"};

    NSLog(@"\n");
    NSLog(@"stim loc stim   on  off type");
    for (long index = 0; index < self.stimList.count; index++) {
        [self.stimList[index] getValue:&stimDesc];
        for (long loc = 0; loc < kNumLocations; loc++) {
            if (loc == 0) {
                NSLog(@"%3ld%4ld  %@%5ld%5ld %@ %.0f", index, loc, stimTypes[stimDesc.stimTypes[loc]],
                  stimDesc.stimOnFrame, stimDesc.stimOffFrame, listTypes[stimDesc.listTypes[loc]],
                  stimDesc.directionsDeg[loc]);
            }
            else {
                NSLog(@"   %4ld  %@           %@ %.0f", loc, stimTypes[stimDesc.stimTypes[loc]],
                  listTypes[stimDesc.listTypes[loc]], stimDesc.directionsDeg[loc]);
            }
        }
    }
    NSLog(@"\n");
}

- (void)dumpStimSequence;
{
    StimDesc stimDesc;
    NSString *string0 = @"Sequence:  ";
    NSString *string1 = @"Interstim: ";

    for (long index = 0; index < self.stimList.count; index++) {
        string0 = [string0 stringByAppendingFormat:@"%@ ",
                    [MTCUtilities stringForStimDescEntry:self.stimList entryIndex:index trialDesc:self.trial]];
    }
    NSLog(@"%@", string0);
    for (long index = 0; index < self.stimList.count - 1; index++) {
        [[self.stimList objectAtIndex:index] getValue:&stimDesc];
        long offFrame = stimDesc.stimOffFrame;
        [[self.stimList objectAtIndex:index + 1] getValue:&stimDesc];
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
            if (stimuli[index] == self.taskGabors[self.trial.targetLoc]) {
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
        if (stimuli[index] == self.taskGabors[kGabor0]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOff) {
                self.lastOffFrame = self.stimFrame;
//                if (activeStimDesc.stimTypes[kGabor0] != kNoStim) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&_currentStimIndex];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
                [task.digitalOut outputEventName:@"stimulusOff" withData:_currentStimIndex];
//                }
                if (++_currentStimIndex < self.stimList.count) {
                    [self.stimList[self.currentStimIndex] getValue:&activeStimDesc];
                }
                // If there was no target (catch trial), we nevertheless need to set a valid targetOnFrame time (now)
                // because the behaveMonitor won't recognize that the trial has ended. The MTCStimulate state monitors
                // targetOnFrame and will advance to endTrial on catch trials.
                else {
                    if (self.targetOnFrame < 0) {
                        self.targetOnFrame = self.stimFrame;
                    }
                    self.stimSequenceUnderway = self.stimulusOn = NO;
                }
                stimCount++;
            }
            else if (stimState & kStimOn) {
                self.lastOnFrame = self.stimFrame;
                [task.digitalOut outputEventName:@"stimulusOn" withData:_currentStimIndex];
                [task.dataDoc putEvent:@"stimulusOn" withData:&_currentStimIndex];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimDesc" withData:&activeStimDesc];
                if (activeStimDesc.listTypes[self.trial.targetLoc] == kTargetStim && self.targetOnFrame < 0) {
                    self.targetOnFrame = self.stimFrame;
                    [task.behaveMonitor markTargetOn];
                    [task.dataDoc putEvent:@"targetOn"];
                    [task.digitalOut outputEventName:@"targetOn" withData:_currentStimIndex];
                }
            }
        }
    }
    if (self.abortStimuli) {
        [task.stimController disable:self.taskGabors];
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
    self.stimList = [[NSMutableArray alloc] init];

// Create and initialize the visual stimuli

    _stimulusOn = NO;
    _taskGabors = [[NSMutableArray alloc] init];
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    for (long g = 0; g < kNumLocations; g++) {
        LLGabor *theGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
        theGabor.achromatic = YES;
        [theGabor bindValuesToKeysWithPrefix:@"MTC"];
        [_taskGabors addObject:theGabor];
    }
    stimDesc.type = kFixTarget;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"MTC"];
    return self;
}

- (void)insertStimSettingsAtIndex:(long)index listTypes:(ListType *)listTypes stimTypes:(RFStimType *)stimTypes;
{
    StimDesc stimDesc;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    
    float relativeDistContrast = [defaults floatForKey:kMTCRelDistContrastKey];
    
    for (long loc = 0; loc < kNumLocations; loc++) {
        stimDesc.listTypes[loc] = listTypes[loc];
        stimDesc.stimTypes[loc] = stimTypes[loc];
        stimDesc.contrasts[loc] = (loc == self.trial.attendLoc) ? 1.0 : relativeDistContrast;
    }
    if (index < 0 || index > self.stimList.count) {
        index = self.stimList.count;
    }
    [self.stimList insertObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)] atIndex:index];
}

- (long)jitteredInterstimFrames;
{
    float frameRateHz = task.stimController.frameRateHz;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long interJitterTauMS = [defaults integerForKey:kMTCInterstimJitterTauMSKey];
    
    long jitteredFrames = [defaults integerForKey:kMTCInterstimMSKey] / 1000.0 * frameRateHz;
    if (interJitterTauMS > 0) {                                     // add in any random addition
        jitteredFrames += -interJitterTauMS * log(1.0 - ((rand() % 10000) / 10000.0)) / 1000.0 * frameRateHz;
    }
    jitteredFrames = MIN(jitteredFrames, 0.400 * frameRateHz);           // limit to 400 ms
    return jitteredFrames;
}

/*
makeStimList()

Make a stimulus list for one trial, with the target in the specified targetIndex position
(0 based counting). The list is made so that each RF stimulus pairing appears n times before any appears (n+1).
In the simplest case, we just draw n unused entries from the done table. If there are fewer than n entries remaining,
we take them all, clear the table, and then proceed.  Provisions are made for the case where several full tables'
worth will be needed to make the list.
 
Lists are constructed so that every RF pair is always preceded by a specific other RF pair (Latin square). Unlike
some other plugins using a similar design, we do not have distrators. There is one and only one target on each
trial.
 
Two types of padding stimuli are used.  Back padding stimuli are inserted in the list after the target, so that the
stream of stimuli continues through the reaction time window. Front stimuli are also optionally put at the start of
the trial. It is standard to exclude at least the first one (or more) stimulus presentation from analysis, and this
is achieved with padding stimuli.  This eliminates stimulus presentations that might not be adapted. The number of
padding stimuli at the end of the trial is determined by stimRateHz and reactTimeMS.  The number of padding stimuli
at the start of the trial is determined by rate of presentation and stimLeadMS.  Note that it is possible to set
parameters so that there will never be anything except targets and padding stimuli (e.g., with a short maxTargetS and
a long stimLeadMS).
*/

- (void)makeStimList;
{
    ListType listTypes[kNumLocations];
    StimDesc stimDesc;
    
    // We need to set targetOnFrame to -1 here, and not in startStimulus because we use it to flag fix-only trials
    // where the animal broke fixation before getting through the fixation period (in which we never reach startStimulus).
    self.targetOnFrame = -1;

    [self.stimList removeAllObjects];                           // clear the stimList in prep for loading
    self.trial = task.trial;                                    // save for preseting and tallying
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long stimDurMS = [defaults integerForKey:kMTCStimDurationMSKey];
    if (stimDurMS == 0) {                                       // no stimulation (fix only)
        return;
    }
    long attendLoc = self.trial.attendLoc;
    long numStim = self.trial.numStim;
    long interstimDurMS = [defaults integerForKey:kMTCInterstimMSKey];
    float stimRateHz = 1000.0 / (stimDurMS + interstimDurMS);
    /*
    frontPadStim are stimuli at the beginning of the sequence that are not counted. This serves to eliminate response
     transients at the start of the sequence. There is always at least one padding stimulus, so that a non-zero contrast
    starting stimulus can be a reference if the target is to come in the second position.
    */
    long frontPadStim;
    long targetIndex = self.trial.targetIndex;
    if (targetIndex > 0) {
        frontPadStim = MAX(1, MIN(targetIndex, ceil([defaults integerForKey:kMTCStimLeadMSKey] / 1000.0 * stimRateHz)));
    }
    else {
        frontPadStim = MAX(1, ceil([defaults integerForKey:kMTCStimLeadMSKey] / 1000.0 * stimRateHz));
    }

    // Count the number of uncompleted conditions in the done table
    long remaining = 0;
    for (long sIndex = 0; sIndex < kStimPerLocation; sIndex++) {
        selectTable[sIndex] = task.pBS->stimDone[self.trial.attendLoc][sIndex];
    }
    short minStimDone = [MTCUtilities minStimDone:selectTable];
    for (long sIndex = 0; sIndex < kStimPerLocation; sIndex++) {    // count number remaining in table
        selectTable[sIndex] -= minStimDone;
        remaining += (selectTable[sIndex] == 0) ? 1 : 0;
    }
    // The start of the list must begin with the number of requested padding stimuli. Mostly these are
    // simply taken at random from all stimuli.  The very first stimulus in the sequence is always a padding stimulus:
    // we must ensure it is visible.  The final front padding stimulus is handled below, so that it is an appropriate
    // stimulus to precede the first valid stimuls
    for (LocType loc = 0; loc < kNumLocations; loc++) {             // all stim types are kFrontPadding
        listTypes[loc] = kFrontPadding;
    }
    long stim;
    for (stim = 0; stim < frontPadStim - 1; stim++) {
        [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self randomVisibleStimTypes]];
    }
    // Do the final front padding stimulus.  Set it to be the appropriate RF stimuli to precede the first valid stimulus.
    if (++stim == targetIndex) {                                    // no valid stimuli coming, use random
        [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self randomVisibleStimTypes]];
    }
    else {                                                          // insert correct preceding stimulus for first valid
        long s;
        for (s = 0; s < kStimPerLocation; s++) {
            if (selectTable[s] == 0) {
                break;
            }
        }
        s = (s == 0) ? kStimPerLocation - 1 : s - 1;
        [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self stimTypesFromSeqIndex:s]];
    }
    
    // Load listTypes with valid stimuli, which will apply up until the targetIndex.
    for (long t = 0; t < kNumLocations; t++) {
        listTypes[t] = kValidStim;
    }
    long limitStim = numStim;
    if (targetIndex > 0) {
        limitStim = MIN(limitStim, targetIndex);
    }
    // If there are fewer than the number of stim we need remaining in the current doneTable,
    // pick up all that are there, clearing the table as we go.
    if (remaining < limitStim - self.stimList.count) {          // need all remaining in block?
        for (long s = 0; s < kStimPerLocation; s++) {
            if (selectTable[s] == 0) {
                [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self stimTypesFromSeqIndex:s]];
            }
            else {
                selectTable[s] = 0;                             // clear out table so it's ready to use
            }
        }
    }
    // For long trials, we might need more than a complete doneTable's worth of stimuli.  If that is the case, keep
    // grabbing full image set until we need less than a full table.  We always start from stim 0, because to do this
    // snippet we will have always done the previous snippet and cleared out any partial lists.
    while (limitStim - self.stimList.count > kStimPerLocation) {
        for (long s = 0; s < kStimPerLocation; s++) {
            [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self stimTypesFromSeqIndex:s]];
        }
    }

    // At this point there are enough available entries in selectTable to fill the rest of the stimList.
    // Note that we might eventuallyget here for long lists that will have done the snippets above, or we might start
    // here if the number needed is smaller than the number remaining in the list.  For that reason, we need
    // to make sure the stimuli have not been taken yet.
    for (long s = 0; self.stimList.count < limitStim; s++) {
        if (selectTable[s] == 0) {
            [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self stimTypesFromSeqIndex:s]];
            selectTable[s]++;
        }
    }
    // If this is not a catch trial, load the target stimulus, using a randomly selected base direction
    if (!self.trial.catchTrial && targetIndex < numStim) {
        for (stim = 0; stim < kNumLocations; stim++) {
            listTypes[stim] = (stim == self.trial.targetLoc) ? kTargetStim : kBackPadding;
        }
        [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self randomVisibleTargetStimTypes]];
    }
    // Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.
    if (![defaults boolForKey:kMTCChangePersistsKey]) {
        listTypes[self.trial.targetLoc] = kBackPadding;
    }
    while (self.stimList.count < numStim) {
        [self insertStimSettingsAtIndex:-1 listTypes:listTypes stimTypes:[self randomVisibleStimTypes]];
    }
    // Force stimuli to drift for an integer number of stimulus cycles
    float frameRateHz = task.stimController.frameRateHz;
    long stimDurFrames = stimDurMS / 1000.0 * frameRateHz;
    float temporalFreqHz = ((LLGabor *)self.taskGabors[0]).temporalFreqHz;
    if (temporalFreqHz > 0 && [[NSUserDefaults standardUserDefaults] boolForKey:kMTCWholeDriftCyclesKey]) {
        float framedStimDurMS = stimDurFrames / frameRateHz * 1000.0;   // stimDur rounded to integer frames
        float temporalPeriodMS = 1000.0 / temporalFreqHz;
        temporalPeriodMS = framedStimDurMS / MAX(1, round(framedStimDurMS / temporalPeriodMS));
        ((LLGabor *)self.taskGabors[0]).temporalFreqHz = 1000.0 / temporalPeriodMS;
    }
    // Now the list is complete.  We make a pass through the list loading the stimulus presention frames and the
    // stimulus directions.  At the same time, for instruction trials we set all the uncued stimuli to kNull, so
    // nothing will appear in those locations.
    float baseDirectionDeg = [defaults floatForKey:kMTCDirectionDegKey];
    long nextStimOnFrame = 0;
    float targetDirectionDeg = -1;
    // preload the locations for the gabors
    NSPoint aziEleDeg[kNumLocations];
    for (long s = 0; s < kNumLocations; s++) {
        aziEleDeg[s] = [MTCUtilities gaborAziEleDeg:s];
    }
    RFStimType targetStimType = kNoStim;
    BOOL allVisible = [defaults boolForKey:kMTCAllVisibleKey];
    for (stim = nextStimOnFrame = 0; stim < self.stimList.count; stim++) {
        [[self.stimList objectAtIndex:stim] getValue:&stimDesc];
        if (self.trial.instructTrial) {                // blank all stimuli at uncued locations on instruction trials
            for (long s = 0; s < kNumLocations; s++) {
                if (s != attendLoc) {
                    stimDesc.listTypes[s] = kNilStim;
                    stimDesc.stimTypes[s] = kNoStim;
                }
            }
        }
        // Set the stimulus parameters
        for (long s = 0; s < kNumLocations; s++)  {
             stimDesc.azimuthDeg[s] = aziEleDeg[s].x;
             stimDesc.elevationDeg[s] = aziEleDeg[s].y;
             stimDesc.contrasts[s] = (stimDesc.stimTypes[s] != kNoStim || (allVisible && !self.trial.instructTrial) ||
                                      (self.trial.instructTrial && s == self.trial.attendLoc)) ? 1.0 : 0.0;
             stimDesc.directionsDeg[s] = (stimDesc.stimTypes[s] == kNullStim)  ?
                                                                    baseDirectionDeg + 180.0 : baseDirectionDeg;
             if (stimDesc.listTypes[s] == kTargetStim) {
                 if (targetDirectionDeg == -1) {        // save first target values in case change persists
                     targetDirectionDeg = stimDesc.directionsDeg[s] + self.trial.directionChangeDeg;
                     targetStimType = stimDesc.stimTypes[s];
                     _trial.targetOnTimeMS = nextStimOnFrame * 1000.0 / task.stimController.frameRateHz;
                 }
                 stimDesc.directionsDeg[s] = targetDirectionDeg;
                 stimDesc.stimTypes[s] = targetStimType;
             }
             stimDesc.directionsDeg[s] += (stimDesc.directionsDeg[s] >= 0.0) ? 0.0 : 360.0;
             stimDesc.directionsDeg[s] -= (stimDesc.directionsDeg[s] < 360.0) ? 0.0 : 360.0;
        }
        // set the on and off frames
        stimDesc.stimOnFrame = nextStimOnFrame;
        stimDesc.stimOffFrame = stimDesc.stimOnFrame + MAX(1, stimDurFrames);
        nextStimOnFrame = stimDesc.stimOffFrame + interstimFrames[[self seqIndexForStimTypes:stimDesc]];
        [self.stimList replaceObjectAtIndex:stim withObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
    }
    task.trial = self.trial;
//    [self dumpStimList];
}

// Return a random RFStimTypes that will be visible at the target position but not necessarily at other positions
- (short *)randomVisibleTargetStimTypes;
{
    static RFStimType indices[kNumLocations];
    for (LocType loc = 0; loc < kNumLocations; loc++) {
        if (loc == self.trial.targetLoc) {
            indices[loc] = kNullStim + (rand() % 2);                    // force visible
        }
        else {
            indices[loc] = kNoStim + (rand() % 3);
        }
    }
    return indices;
}

// Return random stimulus types that will all be visible
- (RFStimType *)randomVisibleStimTypes;
{
    static RFStimType indices[kNumLocations];
    indices[kGabor0] = kNullStim + (rand() % (kRFStimTypes - 1));
    indices[kGabor1] = kNullStim + (rand() % (kRFStimTypes - 1));
    indices[kGaborFar] = kNullStim + (rand() % (kRFStimTypes - 1));
    return indices;
}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    [self.taskGabors makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    _fixSpot = nil;
    _taskGabors = nil;
}

- (long)seqIndexForStimTypes:(StimDesc)stimDesc;
{
    long index;
    long stimIndex = stimDesc.stimTypes[kGabor0] * kRFStimTypes + stimDesc.stimTypes[kGabor1];

    for (index = 0; index < kStimPerLocation; index++) {
        if (stimSequence[index] == stimIndex) {
            break;
        }
    }
    return index;
}

// Shuffle the stimulus sequence by repeated passed along the list and paired substitution

- (void)shuffleStimListFrom:(short)start count:(short)count;
{
    long rep, reps, stim, index, temp, indices[kStimPerLocation];
    NSArray *block;
    
    reps = 5;    
    for (stim = 0; stim < count; stim++) {            // load the array of indices
        indices[stim] = stim;
    }
    for (rep = 0; rep < reps; rep++) {                // shuffle the array of indices
        for (stim = 0; stim < count; stim++) {
            index = rand() % count;
            temp = indices[index];
            indices[index] = indices[stim];
            indices[stim] = temp;
        }
    }
    block = [self.stimList subarrayWithRange:NSMakeRange(start, count)];
    for (index = 0; index < count; index++) {
        self.stimList[(start + index)] = block[indices[index]];
    }
}

// Pick a new stimulus sequence.  The order is random, except we do not want two successive blank stimuli in either
// location.  Blanks in location 0 are values 0, 1, and 2;  Blanks in location 1 are values 0, 3, and 6.  No two
// elements in either sequence can be successive in the sequence, including wraps.  After scrambling, we simply
// check whether that has happened and try again if it has.

- (void)shuffleStimSequence;
{
    BOOL successiveBlanks;
    long index;
    long orderedSequence[kStimPerLocation];
    long tryCounter = 0;
    
    do {
        for (index = 0; index < kStimPerLocation; index++) {   // must reload each pass through the loop
            orderedSequence[index] = index;
        }
        for (index = 0; index < kStimPerLocation; index++) {   // set stimSequence into a random order
            long selected = (rand() % (kStimPerLocation - index));
            stimSequence[index] = orderedSequence[selected];
            for ( ; selected < kStimPerLocation - index - 1; selected++) {
                orderedSequence[selected] = orderedSequence[selected + 1];
            }
        }
        successiveBlanks = NO;
        for (index = 0; index < kStimPerLocation; index++) {
            if (stimSequence[index] / 3 == 0) {            // location 0 is blank
                if (stimSequence[(index + 1) % kStimPerLocation] / 3 == 0) {
                    successiveBlanks = YES;
                   break;
                }
            }
            if (stimSequence[index] % 3 == 0) {            // location 1 is blank
                if ((stimSequence[(index + 1) % kStimPerLocation] % 3) == 0) {
                    successiveBlanks = YES;
                   break;
                }
            }
        }
        tryCounter++;
    } while (successiveBlanks);
    for (index = 0; index < kStimPerLocation; index++) {
        interstimFrames[index] = [self jitteredInterstimFrames];
    }
}

- (void)startStimuli;
{
    StimDesc stimDesc;
//    VisualStimParams stimParams;
    long diodeDelayMS = -1;

    if (!self.stimulusOn) {
        if (self.stimList.count == 0) {                 // no stimuli (fix only): declare the trial done
            [task.behaveMonitor markTargetOn];          // flag this as a successful fixation period
            self.targetOnFrame = 0;
        }
        else {
            self.lastOffFrame = self.lastOnFrame = -1;
            self.currentStimIndex = 0;
            self.firstFrame = -1;
            self.stimFrame = 0;
            self.stimulusOn = YES;
            self.abortStimuli = self.targetOn = NO;
            [self.stimList[self.currentStimIndex] getValue:&activeStimDesc];
            for (long g = 0; g < kNumLocations; g++) {
                LLGabor *gabor = self.taskGabors[g];
                NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
                for (id entry in self.stimList) {
                    [entry getValue:&stimDesc];
                    LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
                    stimParams.onFrame = stimDesc.stimOnFrame;
                    stimParams.offFrame = stimDesc.stimOffFrame;
                    stimParams.azimuthDeg = activeStimDesc.azimuthDeg[g];
                    stimParams.elevationDeg = activeStimDesc.elevationDeg[g];
                    stimParams.directionDeg = stimDesc.directionsDeg[g];
                    stimParams.contrast = stimDesc.contrasts[g];
                    [gaborStimList addObject:stimParams];
//                    [gaborStimList addObject:[NSValue valueWithBytes:&stimParams objCType:@encode(VisualStimParams)]];
                    // We need to tell the behaveMonitor how long between the sequence start and the target onset
                    if (!task.trial.catchTrial && diodeDelayMS < 0 && g == self.trial.targetLoc &&
                                                                        stimDesc.listTypes[g] == kTargetStim)  {
                        diodeDelayMS = stimDesc.stimOnFrame / task.stimController.frameRateHz * 1000;
                        task.behaveMonitor.diodeDelayMS = diodeDelayMS;
                    }
                }
                [gabor setStimSequence:gaborStimList];
            }
            if (task.trial.catchTrial) {
                id entry = [self.stimList lastObject];
                [entry getValue:&stimDesc];
                task.behaveMonitor.diodeDelayMS = stimDesc.stimOnFrame / task.stimController.frameRateHz * 1000;
            }
            NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
            NSArray *names = [NSArray arrayWithObjects:@"azimuth", @"elevation", @"temporalFreq", @"orientation",
                              @"spatialFreq", @"radius", @"sigma", nil];
            float data[] = {[defaults floatForKey:kMTCRFAzimuthDegKey], [defaults floatForKey:kMTCRFElevationDegKey],
                [defaults floatForKey:@"MTCGaborTemporalFreqHz"], [defaults floatForKey:@"MTCGaborDirectionDeg"],
                [defaults floatForKey:@"MTCGaborSpatialFreqCPD"], [defaults floatForKey:@"MTCGaborRadiusDeg"],
                [defaults floatForKey:@"MTCGaborSigmaDeg"]};
            [task.digitalOut outputEventNames:names withData:data];
            [task.stimController atomicEnable:self.taskGabors photodiodeFrame:0];
        }
    }
}

// Take an index for one of the stimuli (out of kStimPerLocation), and return the index values defining the RFStimType
// (no stim, null, preferred) for each of the kNumLocations.  The index passed in is usually incremented each call;
// we use it to access the stimSequence array, which is scrambled, to return stimulus values that are in a
// pseudorandom order.

- (RFStimType *)stimTypesFromSeqIndex:(long)stimType;
{
    static RFStimType indices[kNumLocations];

    indices[kGabor0] = stimSequence[stimType] / kRFStimTypes;
    indices[kGabor1] = stimSequence[stimType] % kRFStimTypes;
//    indices[kGaborFar] = kNoStim + (rand() % kRFStimTypes);
    indices[kGaborFar] = rand() % kRFStimTypes;
    return indices;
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

// Count the stimuli in the StimList as successfully completed
- (void)tallyStimuli;
{
    long index;
    StimDesc stimDesc;
    BOOL validStim;
    
    for (index = 0; index < self.stimList.count; index++) {
        [[self.stimList objectAtIndex:index] getValue:&stimDesc];
        for (long lIndex = 0, valid = YES; lIndex < kNumLocations; lIndex++) {
            validStim = valid & (stimDesc.listTypes[lIndex] == kValidStim);
        }
        if (validStim) {
            task.pBS->stimDone[self.trial.attendLoc][[self seqIndexForStimTypes:stimDesc]]++;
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
