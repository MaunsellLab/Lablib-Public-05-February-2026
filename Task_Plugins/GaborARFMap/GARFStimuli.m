/*
GARFStimuli.m
Stimulus generation for GaborARFMap
March 29, 2003 JHRM
*/

#import "GARF.h"
#import "GaborARFMap.h"
#import "GARFStimuli.h"
#import "GARFUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLVisualStimParams.h>

#define kDefaultDisplayIndex    1       // Index of stim display when more than one display
#define kMainDisplayIndex       0       // Index of main stimulus display
#define kPixelDepthBits         32      // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define        k50msSound                 @"200Hz50msSq"
#define        k100msSound                @"200Hz100msSq"
#define        k200msSound                @"200Hz200msSq"
#define        k300msSound                @"200Hz300msSq"

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"GaborARFMap Stimulus";

@interface GARFStimuli()

@property long gaborCount;

@end

@implementation GARFStimuli

- (void)clearStimLists:(TrialDesc *)pTrial
{
    // tally stim lists first?
    [mapStimList0 removeAllObjects];
    [mapStimList1 removeAllObjects];
}

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
}

- (void)doFixSettings;
{
    [fixSpot runSettingsDialog];
}

- (void)doGabor0Settings;
{
    [[self taskGabor] runSettingsDialog];
}

- (void)dumpStimList:(NSArray *)stimList;
{
    StimDesc stimDesc;
    
    NSLog(@"\n");
    NSLog(@"index: type   on  off    SF  dir  azi  ele type");
    for (long index = 0; index < stimList.count; index++) {
        [stimList[index] getValue:&stimDesc];
        NSLog(@"%5ld:    %d %4ld %4ld  %.2f%5.0f%5.1f%5.1f %s", index, stimDesc.stimType, stimDesc.stimOnFrame, stimDesc.stimOffFrame,
              stimDesc.spatialFreqCPD, stimDesc.directionDeg, stimDesc.azimuthDeg, stimDesc.elevationDeg,
              (stimDesc.stimType == kValidStim) ? "valid" : ((stimDesc.stimType == kTargetStim) ? "target" : "other"));
    }
    NSLog(@"\n");
}

- (void)fixSpotOn;
{
    fixSpot.onFrame = 0;
    fixSpot.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    GaborType gaborIndex;
    StimDesc stimDesc;
    NSArray *stimLists[kGabors] = {taskStimList, mapStimList0, mapStimList1};
    LLGabor *theGabor;
    BOOL stimRemaining;
    StimDesc *pSD = &stimDesc;
    NSString *gaborStrings[] = {@"taskGabor", @"mapping0", @"mapping1"};
    NSSound *toneSound = nil;
    float toneSoundVol;
    long toneDurationIndex;
    
    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        self.stimSequenceUnderway = YES;
        if ([[task.dataController nameOfDeviceForDataOfType:@"photodiode"] isEqualToString:@"Synthetic"] ||
                        [[task.dataController nameOfDeviceForDataOfType:@"photodiode"] isEqualToString:@"None"]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000; // for testing
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];
        }
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        theGabor = nil;                         // find which gabor this state is associated with
        for (gaborIndex = kFirstGabor; gaborIndex < kGabors; gaborIndex++) {
            if (stimuli[index] == gabors[gaborIndex]) {
                theGabor = stimuli[index];
                break;
           }
        }
        if (theGabor != nil) {
            long stimState = ((NSNumber *)states[index]).longValue;
            // must handle stimOff first so the stim counter is correct when off and on are simultaneous
            [stimLists[gaborIndex][currentStimIndex[gaborIndex]] getValue:&stimDesc];
            if (stimState & kStimOff) {
                if (pSD->stimType != kNullStim) {
                    [task.dataDoc putEvent:@"stimulusOff" withData:&gaborIndex];
                    [task.dataDoc putEvent:@"stimulusOffTime"];
                    [task.digitalOut outputEventName:@"stimulusOff" withData:gaborIndex];
                }
                if (self.targetOnFrame < 0) {
                    if (gaborIndex == kMapGabor0) {
                        self.numMap0Completed = pSD->sequenceIndex + 1;
                    }
                    else if (gaborIndex == kMapGabor1) {
                        self.numMap1Completed = pSD->sequenceIndex + 1;
                    }
                }
                ++currentStimIndex[gaborIndex];
            }
            if (stimState & kStimOn && pSD->stimType != kNullStim) {
                [stimLists[gaborIndex][currentStimIndex[gaborIndex]] getValue:&stimDesc];
                pSD->frameRendered = self.stimFrame;
                [task.dataDoc putEvent:@"stimulusOn" withData:&currentStimIndex[gaborIndex]];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimDesc" withData:pSD];
                if ((gaborIndex != kMapGabor0 || !hideLeftCodes) && (gaborIndex != kMapGabor1 || !hideRightCodes)) {
                    NSArray *names = [NSArray arrayWithObjects:@"stimulusOn", gaborStrings[gaborIndex], @"contrast",
                                      @"temporalFreq", @"azimuth", @"elevation", @"orientation", @"spatialFreq", @"radius", @"sigma", @"toneIntensity",@"toneDuration",
                                      nil];
                    float data[] = {gaborIndex, pSD->stimType, pSD->contrastPC / 100.0, pSD->temporalFreqHz,
                        pSD->azimuthDeg, pSD->elevationDeg, pSD->directionDeg, pSD->spatialFreqCPD, pSD->radiusDeg,
                        pSD->sigmaDeg, pSD->toneIntensity, pSD->toneDurationMS};
                    [task.digitalOut outputEventNames:names withData:data];
                }
                
                // Auditory stimulus
                long toneIntensityNorm = pSD->toneIntensity; // tone intensity (0-100)
                //NSLog(@"toneIntensity: %ld", toneIntensityNorm);
                if (toneIntensityNorm >0){
                    
                    toneSoundVol= log10f(1 + 0.09 * toneIntensityNorm);
                    toneDurationIndex = pSD->toneDurationMS; // tone duration
                    if (toneDurationIndex == 0) {
                        toneSound = [NSSound soundNamed:k100msSound];
                        NSLog(@"Tone: 50 ms; toneSoundVol: %f", toneSoundVol);
                    }
                    else if (toneDurationIndex == 1) {
                        toneSound = [NSSound soundNamed:k200msSound];
                        NSLog(@"Tone: 100 ms; toneSoundVol: %f", toneSoundVol);
                    }
                    else if (toneDurationIndex == 2) {
                        toneSound = [NSSound soundNamed:k300msSound];
                        NSLog(@"Tone: 200 ms; toneSoundVol: %f", toneSoundVol);
                     }
                    else if (toneDurationIndex == 1) {
                        toneSound = [NSSound soundNamed:k300msSound];
                        NSLog(@"Tone: 300 ms; toneSoundVol: %f", toneSoundVol);
                     }
                    
                    [task.dataDoc putEvent:@"toneOn"];
                    [task.digitalOut outputEventName:@"toneOn" withData:kToneOnDigitOutCode];
                    [toneSound setVolume: toneSoundVol];
                    
                    if ([toneSound isPlaying]) {     // won't play again if it's still playing
                        [toneSound stop];
                    }
                    [toneSound play];                // play sound
                }
                if (pSD->stimType == kTargetStim) {
                    [task.behaveMonitor markTargetOn];
                    self.targetOnFrame = self.stimFrame;
                    [task.dataDoc putEvent:@"targetOn"];
                    [task.digitalOut outputEventName:@"targetOn" withData:kTargetOnDigitOutCode];
                }
            }
        }
    }
    for (gaborIndex = kFirstGabor, stimRemaining = NO; gaborIndex < kGabors; gaborIndex++) {
        stimRemaining |= currentStimIndex[gaborIndex] < [gaborStimLists[gaborIndex] count];
    }
    if (stimRemaining) {
        if (self.abortStimuli) {
            [task.stimController disable:[NSArray arrayWithObjects:self.taskGabor, self.mappingGabor0,
                                                                                   self.mappingGabor1, nil]];
            [self.taskGabor restore];
            self.stimSequenceUnderway = self.stimulusOn = NO;
        }
    }
    else {
        self.targetOnFrame = (self.targetOnFrame < 0) ? self.stimFrame : self.targetOnFrame;
        self.stimSequenceUnderway = self.stimulusOn = NO;
    }
    self.stimFrame++;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID  description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / task.stimController.frameRateHz];
    taskStimList = [[NSMutableArray alloc] init];
    mapStimList0 = [[NSMutableArray alloc] init];
    mapStimList1 = [[NSMutableArray alloc] init];
    gaborStimLists = @[taskStimList, mapStimList0, mapStimList1];

// Create and initialize the visual stimuli

    _stimulusOn = NO;
    _gaborCount = 0;
    gabors = @[[self initializeGabor:YES layer:3], [self initializeGabor:NO layer:2], [self initializeGabor:NO layer:1]];
    VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 5};
    fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [fixSpot bindValuesToKeysWithPrefix:@"GARF"];
    return self;
}

- (LLGabor *)initializeGabor:(BOOL)taskGabor layer:(long)renderLayer;
{
    LLGabor *gabor;
    
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = renderLayer};
    gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    if (taskGabor) {
        [gabor removeKeysFromBinding:@[kLLTemporalPhaseDegKey, kLLContrastKey, kLLSpatialPhaseDegKey]];
    }
    else {
        [gabor removeKeysFromBinding:@[kLLDirectionDegKey, kLLTemporalPhaseDegKey, kLLContrastKey,
                                       kLLSpatialPhaseDegKey, kLLTemporalFreqHzKey]];
       
    }
    [gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"GARF%ld", _gaborCount++]];
    gabor.achromatic = YES;
    gabor.kdlThetaDeg = 90.0;
    gabor.kdlPhiDeg = 0.0;
    return gabor;
}

- (void)loadGabor:(long)gaborIndex;
{
    LLGabor *gabor = gabors[gaborIndex];
    StimDesc desc, *pSD;

    if (gaborIndex == kTaskGabor) {
        [gabor store];
    }
    [gaborStimLists[gaborIndex][currentStimIndex[gaborIndex]] getValue:&desc];
    pSD = &desc;
    if (pSD->spatialFreqCPD == 0) {                    // Change made by Incheol and Kaushik to get gaussians
        [gabor directSetSpatialPhaseDeg:90.0];
    }
    [gabor directSetSigmaDeg:pSD->sigmaDeg];
    [gabor directSetRadiusDeg:pSD->radiusDeg];
    [gabor directSetAzimuthDeg:pSD->azimuthDeg elevationDeg:pSD->elevationDeg];
    [gabor directSetSpatialFreqCPD:pSD->spatialFreqCPD];
    [gabor directSetDirectionDeg:pSD->directionDeg];
    [gabor directSetContrast:(pSD->stimType == kNullStim) ? 0.0 : pSD->contrastPC / 100.0];
    [gabor directSetTemporalFreqHz:pSD->temporalFreqHz];
    gabor.temporalModulation = pSD->temporalModulation;
    gabor.onFrame = pSD->stimOnFrame;
    gabor.offFrame = pSD->stimOffFrame;
}

- (void)loadPlaid:(LLPlaid *)pld withStimDesc0:(StimDesc *)pSD0 withStimDesc1:(StimDesc *)pSD1;
{
    [pld store];
    [pld directSetSigmaDeg:pSD0->sigmaDeg];
    [pld directSetRadiusDeg:pSD0->radiusDeg];
    [pld directSetAzimuthDeg:pSD0->azimuthDeg elevationDeg:pSD0->elevationDeg];

    if (pSD0->spatialFreqCPD == 0) {
        [pld directSetSpatialPhaseDeg0:90.0];
    }
    [pld directSetSpatialFreqCPD0:pSD0->spatialFreqCPD];
    pld.directionDeg0 = pSD0->directionDeg;
    [pld directSetContrast0:pSD0->contrastPC / 100.0];
    [pld directSetTemporalFreqHz0:pSD0->temporalFreqHz];
    [pld setTemporalModulation0:pSD0->temporalModulation];

    if (pSD1->spatialFreqCPD == 0) {
        [pld directSetSpatialPhaseDeg1:90.0];
    }
    [pld directSetSpatialFreqCPD1:pSD1->spatialFreqCPD];
    pld.directionDeg1 = pSD1->directionDeg;
    [pld directSetContrast1:pSD1->contrastPC / 100.0];
    [pld directSetTemporalFreqHz1:pSD1->temporalFreqHz];
    [pld setTemporalModulation1:pSD1->temporalModulation];
}

/*
makeStimList()

Make stimulus lists for one trial. Three lists are made: one for the task gabor, and one each for the
mapping gabors at the two locations. Each list is constructed as an NSMutableArry of StimDesc structures.

Task Stim List: The target in the specified targetIndex position (0 based counting). 

Mapping Stim List: The list is constructed so that each stimulus type appears n times before any appears (n+1).
Details of the construction, as well as monitoring how many stimuli and blocks have been completed are handled
by mapStimTable.
*/

- (void)makeStimLists;
{
    long targetIndex, stim, stimDurBase, interDurBase;
    long stimDurFrames, interDurFrames, stimJitterPC, interJitterPC, stimJitterFrames, interJitterFrames;
    StimDesc stimDesc;
    LLGabor *tGabor = gabors[kTaskGabor];
    TrialDesc trial = task.trial;
    
    [taskStimList removeAllObjects];
    targetIndex = MIN(trial.targetIndex, trial.numTaskStim);
    
// Now we make a second pass through the list adding the stimulus times.  We also insert 
// the target stimulus (if this isn't a catch trial) and set the invalid stimuli to kNull
// if this is an instruction trial.

    float frameRateHz = task.stimController.frameRateHz;
    stimJitterPC = [task.defaults integerForKey:kGARFStimJitterPCKey];
    interJitterPC = [task.defaults integerForKey:kGARFInterstimJitterPCKey];
    stimDurFrames = ceil([task.defaults integerForKey:kGARFStimDurationMSKey] / 1000.0 * frameRateHz);
    interDurFrames = ceil([task.defaults integerForKey:kGARFInterstimMSKey] / 1000.0 * frameRateHz);
    stimJitterFrames = round(stimDurFrames / 100.0 * stimJitterPC);
    interJitterFrames = round(interDurFrames / 100.0 * interJitterPC);
    stimDurBase = stimDurFrames - stimJitterFrames;
    interDurBase = interDurFrames - interJitterFrames;

    trial.targetOnTimeMS = 0;
    long nextStimOnFrame = 0;
    for (stim = 0; stim < trial.numTaskStim; stim++) {
        // Set the default values
        stimDesc.gaborIndex = kTaskGabor;
        stimDesc.stimType = kValidStim;
        stimDesc.sequenceIndex = stim;
        stimDesc.frameRateHz = frameRateHz;
        stimDesc.contrastPC = 100.0 * tGabor.contrast;
        stimDesc.temporalFreqHz = tGabor.temporalFreqHz;
        stimDesc.azimuthDeg = tGabor.azimuthDeg;
        stimDesc.elevationDeg = tGabor.elevationDeg;
        stimDesc.sigmaDeg = tGabor.sigmaDeg;
        stimDesc.spatialFreqCPD = tGabor.spatialFreqCPD;
        stimDesc.directionDeg = tGabor.directionDeg;
        stimDesc.radiusDeg = tGabor.radiusDeg;
        stimDesc.temporalModulation = tGabor.temporalModulation;
    
        // Special handing at or beyond the target stimulus
        if (stimDesc.sequenceIndex == targetIndex) {
            trial.targetOnTimeMS = nextStimOnFrame / frameRateHz * 1000.0;           // estimated target on
            if (!trial.catchTrial) {
                stimDesc.stimType = kTargetStim;
                stimDesc.directionDeg += trial.orientationChangeDeg;
            }
        }
        if (stimDesc.sequenceIndex > targetIndex && [task.defaults boolForKey:kGARFChangeRemainKey]) {
            if (!trial.catchTrial) {
                stimDesc.stimType = kTargetStim;
                stimDesc.directionDeg += trial.orientationChangeDeg;
            }
        }
        while (stimDesc.directionDeg >= 360) {
            stimDesc.directionDeg -= 360;
        }
        while (stimDesc.directionDeg < 0) {
            stimDesc.directionDeg += 360;
        }

        // Load the information about the on and off frames
        stimDesc.stimOnFrame = nextStimOnFrame;
        if (stimJitterFrames > 0) {
            stimDesc.stimOffFrame = stimDesc.stimOnFrame + 
                    MAX(1, stimDurBase + (rand() % (2 * stimJitterFrames + 1)));
        }
        else {
            stimDesc.stimOffFrame = stimDesc.stimOnFrame + MAX(1, stimDurFrames);
        }
        if (interJitterFrames > 0) {
            nextStimOnFrame = stimDesc.stimOffFrame + MAX(1, interDurBase + (rand() % (2 * interJitterFrames + 1)));
        }
        else {
            nextStimOnFrame = stimDesc.stimOffFrame + MAX(0, interDurFrames);
        }

        // Set to null if HideTaskGaborKey is set
        if ([task.defaults boolForKey:kGARFHideTaskGaborKey]) {
            stimDesc.stimType = kNullStim;
        }
        // Put the stimulus descriptor into the list
        [taskStimList addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
    }
    task.trial = trial;
    
    // The task stim list is done, now we need to get the mapping stim lists

    [task.mapStimTable0 makeMapStimList:mapStimList0 lastFrame:stimDesc.stimOffFrame];
    [task.mapStimTable1 makeMapStimList:mapStimList1 lastFrame:stimDesc.stimOffFrame];
}

- (LLGabor *)mappingGabor0;
{
    return gabors[kMapGabor0];
}

- (LLGabor *)mappingGabor1;
{
    return gabors[kMapGabor1];
}

- (void)releaseStimuli;
{
    [fixSpot unbindValues];
    [gabors makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    gabors = nil;
    fixSpot = nil;
}

// Shuffle the stimulus sequence by repeated passed along the list and paired substitution

- (void)shuffleStimListFrom:(short)start count:(short)count;
{
    long rep, reps, stim, index, temp, indices[kMaxOriChanges];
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
    block = [taskStimList subarrayWithRange:NSMakeRange(start, count)];
    for (index = 0; index < count; index++) {
        taskStimList[(start + index)] = block[indices[index]];
    }
}

- (void)startStimSequence;
{
    long diodeDelayMS = -1;
    StimDesc stimDesc;
    NSArray *stimLists[kGabors] = {taskStimList, mapStimList0, mapStimList1};

    if (!self.stimulusOn) {
        hideLeftCodes = [[NSUserDefaults standardUserDefaults] boolForKey:kGARFHideLeftDigitalKey];
        hideRightCodes = [[NSUserDefaults standardUserDefaults] boolForKey:kGARFHideRightDigitalKey];
        for (GaborType gaborIndex = kFirstGabor; gaborIndex < kGabors; gaborIndex++) {
            currentStimIndex[gaborIndex] = 0;
            self.numMap0Completed = self.numMap1Completed = 0;
            [self loadGabor:gaborIndex];
        }
        /* Set up the plaid if used. Instead of showing two gabors, we can "merge" them together and draw a plaid.
         In that situation, the azimuth, elevation, sigma and radius of MappingGabor0 are used.
         We simply set the stimTypes of kMapGabor0 and kMapGabor1 to Null so that they are not displayed, and set
         up the plaid instead. Plaid uses stimOn, stimOff and Frame number (see below) of MappingGabor0.
         */
        self.firstFrame = self.targetOnFrame = -1;
        self.stimFrame = 0;
        self.stimulusOn = YES;
        self.abortStimuli = NO;
        for (long g = kFirstGabor; g < kGabors; g++) {
            NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
            for (id entry in stimLists[g]) {
                [entry getValue:&stimDesc];
                LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
                stimParams.onFrame = stimDesc.stimOnFrame;
                stimParams.offFrame = stimDesc.stimOffFrame;
                stimParams.azimuthDeg = stimDesc.azimuthDeg;
                stimParams.elevationDeg = stimDesc.elevationDeg;
                stimParams.directionDeg = stimDesc.directionDeg;
                stimParams.contrast = (stimDesc.stimType == kNullStim) ? 0.0 : stimDesc.contrastPC / 100.0;
                stimParams.temporalFreqHz = stimDesc.temporalFreqHz;
                stimParams.sigmaDeg = stimDesc.sigmaDeg;
                stimParams.radiusDeg = stimDesc.radiusDeg;
                [gaborStimList addObject:stimParams];
                // We need to tell the behaveMonitor how long between the sequence start and the target onset
                if (g == kTaskGabor && !task.trial.catchTrial && diodeDelayMS < 0 && stimDesc.stimType == kTargetStim)  {
                    diodeDelayMS = stimDesc.stimOnFrame / task.stimController.frameRateHz * 1000;
                    task.behaveMonitor.diodeDelayMS = diodeDelayMS;
                }
            }
            [gabors[g] setStimSequence:gaborStimList];
        }
        [task.stimController atomicEnable:gabors photodiodeFrame:0];
    }
}

// Stop displaying all stimuli, including fix spot

- (void)stopAllStimuli;
{
    [task.stimController disable:[NSArray arrayWithObject:fixSpot]];
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

- (LLGabor *)taskGabor;
{
    return gabors[kTaskGabor];
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
