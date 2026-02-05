/*
SDSStimuli.m
Stimulus generation for SignalDetection4
February 6, 2017 JHRM
*/

#import "SDS.h"
#import "SDSStimuli.h"
#import "SDSUtilities.h"

#define kTargetGreen            1.0
#define kMidGray                0.5

NSString *stimulusMonitorID = @"SignalDetection4 Stimulus";

@implementation SDSStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [stimList release];
    self.fixSpot = nil;
    self.gabor1 = nil;
    self.gabor0 = nil;
    self.targetSpot = nil;
    self.nonTargetSpot = nil;
    self.cueSpot = nil; //Temporary: SG
    self.monitor = nil;
    [super dealloc];
}

- (void)doCueSettings;  //Temporary: SG
{
    [self.cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
    [self.fixSpot runSettingsDialog];
}

- (void)doFixSpots;
{
    [task.stimWindow lock];
    task.stimWindow.scaleOffsetDeg = task.eyeCalibrator.offsetDeg;
    [task.stimWindow scaleDisplay];
    glClear(GL_COLOR_BUFFER_BIT);
    [self.fixSpot draw];
    [self.targetSpot draw];
    [self.nonTargetSpot draw];
    [[NSOpenGLContext currentContext] flushBuffer];
    [task.stimWindow unlock];
}

- (void)doGabor0Settings;
{
    [self.gabor0 runSettingsDialog];
}

- (void)doGabor1Settings;
{
    [self.gabor1 runSettingsDialog];
}

- (void)doOneStimType;
{
    long gaborFrame, indOriStep0, indOriStep1, gaborStartFrame, gaborEndFrame;
    NSTimeInterval laserTimeEnd;
    float originalDirDeg0, originalDirDeg1;
    double lastFinish = -1;
    
    @autoreleasepool {
        [LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];

        // Set up the stimulus calibration, including the offset then present the stimulus sequence
        [task.stimWindow lock];
        task.stimWindow.scaleOffsetDeg = task.eyeCalibrator.offsetDeg;
        [task.stimWindow scaleDisplay];

        // Set up the gabors
        //originalDirDeg0 = [self.gabor0 directionDeg];            // Save for restore
        //originalDirDeg1 = [self.gabor1 directionDeg];
        indOriStep0 = rand() % 36;
        indOriStep1 = rand() % 36;
        while (indOriStep1 == indOriStep0 | labs(indOriStep1 - indOriStep0) == 18) {
            indOriStep1 = rand() % 36;
        }
        originalDirDeg0 = 5 * indOriStep0; // To randomize base orientations every trial in steps of 5 deg
        originalDirDeg1 = 5 * indOriStep1;
        NSLog(@"%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%");
        NSLog(@"stimType %ld", stimType);
        NSLog(@" Gabor frames to do %ld, stimEndFrame %ld", stimDescs[stimType].stimFrames, stimDescs[stimType].stimEndFrame);

        [self loadGaborsWithStimDesc:&stimDescs[stimType]];

        // Do a pulse train on every sample stimulus.  If there is no laser stimulus, the power will be zero.
        
        if (stimType == kSampleStim) {
            [stimTrainDevice outputDigitalEvent:kPulseTrainOnDigitOutCode withData:(kPulseTrainOnDigitOutCode+1)];
            [[task dataDoc] putEvent:@"laserOn"];
        }
        NSLog(@"   doOneStimType: clear and draw");
        glClear(GL_COLOR_BUFFER_BIT);
        [self.fixSpot draw];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();

        gaborStartFrame = stimDescs[stimType].gaborStartFrame;
        gaborEndFrame = stimDescs[stimType].gaborEndFrame;
        NSLog(@"   doOneStimType: start draw loop");
        laserTimeEnd = [LLSystemUtil timeFromNow:0.0];      // default to no laser wait
        for (gaborFrame = 0; gaborFrame <= stimDescs[stimType].stimEndFrame && !abortStimuli; gaborFrame++) {
            if (stimType == kSampleStim && gaborFrame == stimDescs[stimType].laserStartFrame) {
                [stimTrainDevice stimulate];
                laserTimeEnd = [LLSystemUtil timeFromNow:laserDurationMS];
                //[task.dataDoc putEvent:@"pulseTrainData"];
                NSLog(@" laser train starting, frame %ld", gaborFrame);
            }
            glClear(GL_COLOR_BUFFER_BIT);
            [self.gabor0 directSetFrame:@(gaborFrame)];    // advance for temporal modulation
            [self.gabor1 directSetFrame:@(gaborFrame)];    // advance for temporal modulation
            if (gaborFrame >= gaborStartFrame && gaborFrame < gaborEndFrame) {
                [self.gabor0 draw];
                [self.gabor1 draw];
                if (stimType == kSampleStim) {
                    [self.cueSpot draw];
                }
            }
            [self.fixSpot draw];
            [self.targetSpot draw];
            [self.nonTargetSpot draw];
            if (lastFinish > 0) {
                if ([LLSystemUtil getTimeS] - lastFinish < 0.002) {
                    usleep(2000);
                }
            }
            [[NSOpenGLContext currentContext] flushBuffer];
            glFinish();
            lastFinish = [LLSystemUtil getTimeS];
            if (gaborFrame >= gaborStartFrame && gaborFrame <= gaborEndFrame) {
                if (gaborFrame > gaborStartFrame) {
                    [self.monitor recordEvent];
                }
                if (gaborFrame == gaborStartFrame) {
                    [self.monitor reset];
                    [stimTrainDevice outputDigitalEvent:kStimulusOnDigitOutCode withData:stimType];
                    [task.dataDoc putEvent:@"stimulusOn" withData:&stimType];
                    [task.dataDoc putEvent:@"stimulusOnTime"];
                    [task.dataDoc putEvent:@"stimulus" withData:&stimDescs[stimType]];
                    NSLog(@" gabor first on, frame %ld", gaborFrame);
               }
                if (gaborFrame == gaborEndFrame) {                                  // didn't draw gabors this frame
                    [stimTrainDevice outputDigitalEvent:kStimulusOffDigitOutCode withData:stimType];
                    [task.dataDoc putEvent:@"stimulusOff" withData:&stimType];
                    [task.dataDoc putEvent:@"stimulusOffTime"];
                    self.gaborOn = NO;
                    NSLog(@" gabor first off, frame %ld", gaborFrame);
                }
            }
       }
        NSLog(@" completed %ld frames", gaborFrame - 1);
        NSLog(@"%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%");

        // Clear the display and leave the back buffer cleared

        glClear(GL_COLOR_BUFFER_BIT);
        [self.fixSpot draw];                                             // fix spot remains between samples and tests
        [self.targetSpot draw];
        [self.nonTargetSpot draw];
        [[NSOpenGLContext currentContext] flushBuffer];
        glFinish();

        // The temporal counterphase might have changed some settings.  We restore these here.

        self.gabor0.directionDeg = originalDirDeg0;                    // Restore gabor directions
        self.gabor1.directionDeg = originalDirDeg1;
        // We're not currently using the sampled data, but it is collected here.  The data should be available
        // as soon as the stimulus train has completed.
        NSLog(@"doOneStimType: waiting for laser time");
        while (![LLSystemUtil timeIsPast:laserTimeEnd]) {};
        NSLog(@"    stimTrainDevice waitTime has elapsed");
  
=        self.stimulusOn = abortStimuli = NO;
        [task.stimWindow unlock];
    }
}

- (void)dumpStimList;
{
    long stim;
    
    NSLog(@"     Dir0   Dir1");
    for (stim = kSampleStim; stim < kStimTypes; stim++) {
        NSLog(@"%4ld:\t%3.0f \t%3.0f\n", stimDescs[stim].stimType, stimDescs[stim].directionDeg[0],
                                stimDescs[stim].directionDeg[1]);
    }
    NSLog(@"\n");
}

- (void)erase;
{
    [task.stimWindow lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
    [task.stimWindow unlock];
}

- (LLGabor *)gaborWithIndex:(long)index;
{
    switch (index) {
    case 0:
        return self.gabor0;
        break;
    case 1:
        return self.gabor1;
        break;
    default:
        return nil;
        break;
    }
    return nil;
}

- (instancetype)init;
{
    float frameRateHz = task.stimWindow.frameRateHz; 
    
    if (!(self = [super init])) {
        return nil;
    }
    self.monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID
                                         description:@"Stimulus frame intervals"] autorelease];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / frameRateHz];
    stimList = [[NSMutableArray alloc] init];
    
// Create and initialize the visual stimuli

    self.gabor0 = [[self initGabor:0] autorelease];
    self.gabor1 = [[self initGabor:1] autorelease];
    self.fixSpot = [[[LLFixTarget alloc] init] autorelease];
    [self.fixSpot bindValuesToKeysWithPrefix:@"SDSFix"];
    self.targetSpot = [[[LLFixTarget alloc] init] autorelease];
    [self.targetSpot bindValuesToKeysWithPrefix:@"SDSTargetSpot"];
    self.nonTargetSpot = [[[LLFixTarget alloc] init] autorelease];
    [self.nonTargetSpot bindValuesToKeysWithPrefix:@"SDSNonTargetSpot"];
    self.cueSpot = [[[LLFixTarget alloc] init] autorelease];
    [self.cueSpot bindValuesToKeysWithPrefix:@"SDSCue"];
    [self.cueSpot setState:YES];

// Register for notifications about changes to the gabor settings

    return self;
}

- (LLGabor *)initGabor:(long)idNumber;
{
    LLGabor *gabor;
    
    gabor = [[LLGabor alloc] init];                // Create a gabor stimulus
    [gabor setDisplays:task.stimWindow.displays displayIndex:task.stimWindow.displayIndex];
    [gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"SDS%ld", idNumber]];
    return gabor;
}

- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
{
    [self.gabor0 directSetDirectionDeg:pSD->directionDeg[0]];
    [self.gabor0 directSetContrast:pSD->contrastPC[0] / 100.0];
    [self.gabor1 directSetDirectionDeg:pSD->directionDeg[1]];
    [self.gabor1 directSetContrast:pSD->contrastPC[1] / 100.0];
}

- (void)makeStimuli:(TrialDesc *)pTrial; // assigning properties, but not actually drawing until 'doOneStimType'
{
    long stim, loc, sampleFrames, testFrames, stimJitterPC;
    long sampleJitterFrames, fixateMS, gateStartDelayMS, pulseStartDelayMS;
    float frameRateHz, frameMS, baseOri, powerMW;
    PulseTrainData *pTrain;

    trial = *pTrial;
    
    // set up for number of display frames
    
    frameRateHz = task.stimWindow.frameRateHz;
    sampleFrames = ceil([[NSUserDefaults standardUserDefaults] integerForKey:kSDSSampleMSKey] / 1000.0 * frameRateHz);
    stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames);       // load the number of display frames
    stimJitterPC = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSStimJitterPCKey];
    sampleJitterFrames = round(sampleFrames / 100.0 * stimJitterPC);
        if (sampleJitterFrames > 0) {                                   // only sample stimuli have jitter
            stimDescs[kSampleStim].stimFrames += (rand() % (sampleJitterFrames + 1));
        }
    testFrames = ceil([[NSUserDefaults standardUserDefaults] integerForKey:kSDSTestMSKey] / 1000.0 * frameRateHz);
        stimDescs[kTestStim].stimFrames = MAX(1, testFrames);

    for (loc = 0; loc < kLocations; loc++) {
        stimDescs[kSampleStim].isTarget[loc] = NO;                      // sample is never a target
        stimDescs[kTestStim].isTarget[loc] = ((loc == pTrial->correctLoc) && !pTrial->nonTargetTrial);
        baseOri = ((loc == 0) ? self.gabor0.directionDeg : self.gabor1.directionDeg);
        for (stim = kSampleStim; stim < kStimTypes; stim++) {
            stimDescs[stim].stimType = stim;                            // load stimulus index
            stimDescs[stim].directionDeg[loc] = pTrial->trialSide[loc].oriDegs[stim] + baseOri;
        }
        if (loc == pTrial->correctLoc) {
            stimDescs[kSampleStim].contrastPC[loc] = stimDescs[kTestStim].contrastPC[loc] = 100.0;
        }
        else {
            stimDescs[kSampleStim].contrastPC[loc] = (pTrial->instructTrial) ? 0.0 : 100.0;
            stimDescs[kTestStim].contrastPC[loc] = 0.0;
        }
    }
   //    [self dumpStimList];

    // We never stimulate on the test stimuli.  So null the laser settings for the test

    stimDescs[kTestStim].gaborStartFrame = 0;
    stimDescs[kTestStim].gaborEndFrame = stimDescs[kTestStim].stimEndFrame = stimDescs[kTestStim].stimFrames;
    stimDescs[kTestStim].laserStartFrame = stimDescs[kTestStim].laserGateMS = 0;
    stimDescs[kTestStim].doLaser = NO;

    // We always run the laser, even when there is no stim. This ensures that the shutter noise is there on
    // every trial.  When there is to be no laser, we set the laser power to zero

    powerMW = (trial.stimTrial) ? [[NSUserDefaults standardUserDefaults] floatForKey:kSDSLaserPowerMWKey] : 0.0;
    pTrain = [SDSUtilities opticalTrainParameters:powerMW];
    laserDurationMS = pTrain->durationMS + 2 * pTrain->gatePorchMS + 10;               // save for presentation
    if (pTrain->amplitude == -FLT_MAX) {                // Invalid amplitude request -- stop running
        task.mode = kTaskIdle;
        return;
    }
    fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixateMSKey];
    frameMS = 1000.0 / task.stimWindow.frameRateHz;
    pulseStartDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSDelayFromSampleMSKey];
    pulseStartDelayMS = MAX(pulseStartDelayMS, -fixateMS + kMinGatePorchMS + frameMS);  // (re gabor)
    gateStartDelayMS = pulseStartDelayMS - kMinGatePorchMS;     // shortest allowed gate start delay (re gabor)
    NSLog(@"*****************************");
    NSLog(@" laserPower %.3f mW", powerMW);
    trial.laserPowerMW = powerMW;
    NSLog(@" fixateMS: %ld pulseStartDelay: %ld, gateStartDelayMS %ld", fixateMS, pulseStartDelayMS, gateStartDelayMS);
    stimDescs[kSampleStim].doLaser = YES;
    if (gateStartDelayMS >= 0) {                        // laser follows video
        NSLog(@" laser follows gabor");
        stimDescs[kSampleStim].gaborStartFrame = 0;     // first and last frames of the gabor
        stimDescs[kSampleStim].gaborEndFrame = stimDescs[kSampleStim].stimFrames;
        stimDescs[kSampleStim].laserStartFrame = floor(gateStartDelayMS / frameMS);     // start of laser gate
        pTrain->gatePorchMS = kMinGatePorchMS + gateStartDelayMS - stimDescs[kSampleStim].laserStartFrame * frameMS;
        NSLog(@" frames: gabor start %ld end %ld (%.1f ms)", stimDescs[kSampleStim].gaborStartFrame,
              stimDescs[kSampleStim].gaborEndFrame,
              (stimDescs[kSampleStim].gaborEndFrame - stimDescs[kSampleStim].gaborStartFrame) * frameMS);
        NSLog(@" frames: laser start %ld laser porchMS %ld (pulses %.1f ms after gabor)",
              stimDescs[kSampleStim].laserStartFrame,
              pTrain->gatePorchMS, stimDescs[kSampleStim].laserStartFrame * frameMS + pTrain->gatePorchMS);
    }
    else {                                              // video follows laser
        NSLog(@" gabor follows laser");
        stimDescs[kSampleStim].laserStartFrame = 0;
        stimDescs[kSampleStim].gaborStartFrame = ceil(-gateStartDelayMS / frameMS);
        stimDescs[kSampleStim].gaborEndFrame = stimDescs[kSampleStim].gaborStartFrame +
                                                                                stimDescs[kSampleStim].stimFrames;
        pTrain->gatePorchMS = stimDescs[kSampleStim].gaborStartFrame * frameMS + pulseStartDelayMS;
        NSLog(@" frames: gabor start %ld end %ld (%.1f ms)", stimDescs[kSampleStim].gaborStartFrame,
              stimDescs[kSampleStim].gaborEndFrame,
              (stimDescs[kSampleStim].gaborEndFrame - stimDescs[kSampleStim].gaborStartFrame) * frameMS);
        NSLog(@" frames: laser start %ld laser porchMS %ld (pulses %.1f ms before gabor)",
              stimDescs[kSampleStim].laserStartFrame, pTrain->gatePorchMS,
              stimDescs[kSampleStim].gaborStartFrame * frameMS - pTrain->gatePorchMS);
  }
    stimDescs[kSampleStim].stimEndFrame = MAX(stimDescs[kSampleStim].gaborEndFrame,
          stimDescs[kSampleStim].laserStartFrame + ceil((2.0 * pTrain->gatePorchMS + pTrain->durationMS) / frameMS));
    [stimTrainDevice setTrainParameters:pTrain];
    NSLog(@" frames: stimEnd %ld (%.1f ms)", stimDescs[kSampleStim].stimEndFrame,
          stimDescs[kSampleStim].stimEndFrame * frameMS);
    
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr) pTrain];
    NSLog(@"*****************************");
}

- (void)presentStimulus:(long)type;
{
    if (self.stimulusOn) {
        return;
    }
    stimType = type;
    self.stimulusOn = self.gaborOn = YES;
    [NSThread detachNewThreadSelector:@selector(doOneStimType) toTarget:self withObject:nil];
}

- (void)setFixSpotState:(BOOL)state;
{
    self.fixSpot.state = state;
    if (state) {
        if (!self.stimulusOn) {
            [self doFixSpots];
        }
    }
    else {
        [task.stimWindow lock];
        task.stimWindow.scaleOffsetDeg = task.eyeCalibrator.offsetDeg;
        [task.stimWindow scaleDisplay];
        glClear(GL_COLOR_BUFFER_BIT);
        [self.targetSpot draw];
        [self.nonTargetSpot draw];
//        [self.cueSpot draw];   //Temporary: SG
        [[NSOpenGLContext currentContext] flushBuffer];
        [task.stimWindow unlock];
        [task.dataDoc putEvent:@"fixOff"];
        [stimTrainDevice outputDigitalEvent:kFixOffDigitOutCode withData:(kFixOffDigitOutCode + 1)];
    }
}

- (void)setTargetSpots:(BOOL)state;
{
    LLFixTarget *wrongTarget, *correctTarget;

    self.targetSpot.state = state;
    self.nonTargetSpot.state = state;
    if (state) {
        correctTarget = (trial.nonTargetTrial) ? self.nonTargetSpot : self.targetSpot;
        wrongTarget = (trial.nonTargetTrial) ? self.targetSpot : self.nonTargetSpot;
        correctTarget.foreColor = [correctTarget.foreColor colorWithAlphaComponent:1.0];
        wrongTarget.foreColor = [wrongTarget.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                               floatForKey:kSDSWrongTargetAlphaKey]];
        if (!self.stimulusOn) {
            [self doFixSpots];
        }
    }
    else {
        self.targetSpot.foreColor = [self.targetSpot.foreColor colorWithAlphaComponent:1.0];
        self.nonTargetSpot.foreColor = [self.nonTargetSpot.foreColor colorWithAlphaComponent:1.0];
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    [self.fixSpot setState:NO];
    [self.targetSpot setState:NO];
    [self.nonTargetSpot setState:NO];
    if (self.stimulusOn) {
        abortStimuli = YES;
        while (self.stimulusOn) {};
        abortStimuli = NO;
    }
    else {
        [self erase];
    }
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindStimuli;
{
    [self.cueSpot unbindValues];
    [self.fixSpot unbindValues];
    [self.gabor0 unbindValues];
    [self.gabor1 unbindValues];
    [self.nonTargetSpot unbindValues];
    [self.targetSpot unbindValues];
}
@end
