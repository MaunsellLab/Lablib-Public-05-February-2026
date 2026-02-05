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
    self.fixTarget = nil;
    self.gabor1 = nil;
    self.gabor0 = nil;
    self.targetSpot = nil;
    self.nonTargetSpot = nil;
    self.cueSpot = nil;
    self.monitor = nil;
}

- (void)doCueSettings;
{
    [self.cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
    [self.fixTarget runSettingsDialog];
}

- (void)doGabor0Settings;
{
    [self.gabor0 runSettingsDialog];
}

- (void)doGabor1Settings;
{
    [self.gabor1 runSettingsDialog];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState, sType;

    if (self.stimFrame == 0) {
        [self.monitor reset];
        self.stimSequenceUnderway = YES;
   }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        stimState = ((NSNumber *)states[index]).longValue;
        if (stimState & kStimOn) {
            if (stimuli[index] == self.fixTarget) {
                [task.dataDoc putEvent:@"fixOn"];
                [stimTrainDevice outputDigitalEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
            }
            if (stimuli[index] == self.cueSpot) {
                [task.dataDoc putEvent:@"fixOn"];
                NSLog(@"Cue turned on");
                [stimTrainDevice outputDigitalEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
            }
            if (stimuli[index] == self.targetSpot) {
                [task.dataDoc putEvent:@"targetSpots"];
                [task.dataDoc putEvent:@"tooFast"];
                [stimTrainDevice outputDigitalEvent:kTargetOnDigitOutCode withData:(kTargetOnDigitOutCode+1)];
            }
            if (stimuli[index] == self.gabor0 || stimuli[index] == self.gabor1) {
                // Do a pulse train on every sample stimulus.  If there is no laser stimulus, the power will be zero.
                if (self.stimType == kSampleStim) {
                    [stimTrainDevice outputDigitalEvent:kPulseTrainOnDigitOutCode withData:(kPulseTrainOnDigitOutCode+1)];
                }
                sType = self.stimType;
                [task.dataDoc putEvent:@"stimulusOn" withData:&sType];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulus" withData:&stimDescs[self.stimType]];
                NSLog(@" gabor first on, frame %ld", self.gabor0.frameCounter);
            }
            if (stimuli[index] == self.nullStimulus) {
                [stimTrainDevice stimulate];
                [stimTrainDevice outputDigitalEvent:kPulseTrainOnDigitOutCode withData:(kPulseTrainOnDigitOutCode+1)];
                [[task dataDoc] putEvent:@"pulseTrainOn"];
                NSLog(@" laser train starting, frame %ld", stimDescs[self.stimType].laserStartFrame);
            }
        }
        else if (stimState & kStimOff) {
            if (stimuli[index] == self.fixTarget) {
                [task.dataDoc putEvent:@"fixOff"];
                [stimTrainDevice outputDigitalEvent:kFixOffDigitOutCode withData:(kFixOffDigitOutCode + 1)];
            }
            if (stimuli[index] == self.cueSpot) {
                NSLog(@"Cue turned off");
            }
            if (stimuli[index] == self.targetSpot) {
            }
            if (stimuli[index] == self.gabor0 || stimuli[index] == self.gabor1) {
                if (self.stimType == kSampleStim && self.gaborOn) {
                    [stimTrainDevice outputDigitalEvent:kStimulusOffDigitOutCode withData:self.stimType];
                    sType = self.stimType;
                    [task.dataDoc putEvent:@"stimulusOff" withData:&sType];
                    [task.dataDoc putEvent:@"stimulusOffTime"];
                }
                self.gaborOn = NO;
                [self.gabor0 restore];
                [self.gabor1 restore];
                NSLog(@"Gabor off frame %ld", ((LLVisualStimulus *)stimuli[index]).frameCounter);
            }
        }
    }
    self.stimFrame++;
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

- (LLGabor *)gaborInit:(long)idNumber;
{
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    LLGabor *gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"SDS%ld", idNumber]];
    return gabor;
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
    float frameRateHz = task.stimController.frameRateHz; 
    
    if (!(self = [super init])) {
        return nil;
    }
    self.stimFrame = -1;
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / frameRateHz];
    stimList = [[NSMutableArray alloc] init];
    
// Create and initialize the visual stimuli

    _gabor0 = [self gaborInit:0];
    _gabor1 = [self gaborInit:1];

    VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 3};
    _fixTarget = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixTarget bindValuesToKeysWithPrefix:@"SDSFix"];
    stimDesc.renderLayer = 2;
    _targetSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_targetSpot bindValuesToKeysWithPrefix:@"SDSTargetSpot"];
    _nonTargetSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_nonTargetSpot bindValuesToKeysWithPrefix:@"SDSNonTargetSpot"];
    stimDesc.renderLayer = 2;
    _cueSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_cueSpot bindValuesToKeysWithPrefix:@"SDSCue"];
    stimDesc.renderLayer = -1;
    stimDesc.type = kNullStimulus;
    _nullStimulus = (LLNullStimulus *)[task.stimController newVisualStimulus:stimDesc];
    return self;
}

- (void)makeStimuli:(TrialDesc *)pTrial; // assigning properties, but not actually drawing until 'doOneStimType'
{
    long stim, loc, sampleFrames, testFrames, stimJitterPC;
    long sampleJitterFrames, fixateMS, gateStartDelayMS, pulseStartDelayMS;
    float frameRateHz, frameMS, baseOri, powerMW;
    PulseTrainData *pTrain;

    trial = *pTrial;
    
    // set up for number of display frames
    
    frameRateHz = task.stimController.frameRateHz;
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
//        if (pTrial->trialSide[loc].oriIndices[kSampleStim] > 0) {     // sample index sets base or base + 90¡
//            baseOri += 90.0;
//        }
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
    if (pTrain->amplitude == -FLT_MAX) {                // Invalid amplitude request -- stop running
        task.mode = kTaskIdle;
        return;
    }
    fixateMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixateMSKey];
    frameMS = 1000.0 / task.stimController.frameRateHz;
    pulseStartDelayMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSDelayFromSampleMSKey];
    pulseStartDelayMS = MAX(pulseStartDelayMS, -fixateMS + kMinGatePorchMS + frameMS);  // (re gabor)
    gateStartDelayMS = pulseStartDelayMS - kMinGatePorchMS;     // shortest allowed gate start delay (re gabor)
    NSLog(@"*****************************");
    NSLog(@" laserPower %.3f mW", powerMW);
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
    NSLog(@"*****************************");
}

//- (void)setCueSpot:(BOOL)state location:(long)loc foreColor:(NSColor*)foreColor;
//{
//    if (state && !self.cueOn) {
//        NSLog(@"Enabling Cue");
//        self.cueOn = YES;
//        self.cueSpot.onFrame = 0;
//        self.cueSpot.offFrame = -1;
//        self.cueSpot.foreColor = foreColor;
//        if (loc == kAttend0) {
//            [self.cueSpot setAzimuthDeg:self.gabor0.azimuthDeg elevationDeg:self.gabor0.elevationDeg];
//        }
//        if (loc == kAttend1) {
//            [self.cueSpot setAzimuthDeg:self.gabor1.azimuthDeg elevationDeg:self.gabor1.elevationDeg];
//        }
//        [task.stimController atomicEnable:[NSArray arrayWithObject:self.cueSpot]];
//    }
//    else if (!state && self.cueOn) {
//        NSLog(@"Disabling Cue");
//        self.cueOn = NO;
//        [self.cueSpot offAtNextFrame];
//    }
//}

- (void)setGabors:(BOOL)state stimType:(long)type cueForeColor:(NSColor *)foreColor;
{
    long indOriStep0, indOriStep1;
//    float originalDirDeg0, originalDirDeg1;
    NSMutableArray *enableArray;

    if (state && !self.gaborOn) {
        self.gaborOn = YES;
        self.stimType = type;
        [self.gabor0 store];
        [self.gabor1 store];
        indOriStep0 = rand() % 36;
        indOriStep1 = rand() % 36;
        while (indOriStep1 == indOriStep0 | labs(indOriStep1 - indOriStep0) == 18) {
            indOriStep1 = rand() % 36;
        }
//        originalDirDeg0 = 5 * indOriStep0; // To randomize base orientations every trial in steps of 5 deg
//        originalDirDeg1 = 5 * indOriStep1;
        [self.gabor0 directSetDirectionDeg:stimDescs[self.stimType].directionDeg[0]];
        [self.gabor0 directSetContrast:stimDescs[self.stimType].contrastPC[0] / 100.0];
        [self.gabor1 directSetDirectionDeg:stimDescs[self.stimType].directionDeg[1]];
        [self.gabor1 directSetContrast:stimDescs[self.stimType].contrastPC[1] / 100.0];
        self.gabor0.onFrame = self.gabor1.onFrame = stimDescs[self.stimType].gaborStartFrame;
        self.gabor0.offFrame = self.gabor1.offFrame = stimDescs[self.stimType].gaborEndFrame;
        enableArray = [[NSMutableArray alloc] initWithArray:[NSArray arrayWithObjects:self.gabor0, self.gabor1, nil]];
        if (self.stimType == kSampleStim) {
            self.nullStimulus.onFrame = stimDescs[self.stimType].laserStartFrame;
            self.nullStimulus.offFrame = stimDescs[self.stimType].laserStartFrame + 1;
            [enableArray addObject:self.nullStimulus];
            self.cueSpot.onFrame = stimDescs[self.stimType].gaborStartFrame;
            self.cueSpot.offFrame = stimDescs[self.stimType].gaborEndFrame;
            self.cueSpot.foreColor = [foreColor colorWithAlphaComponent:
                                      [[NSUserDefaults standardUserDefaults] floatForKey:kSDSTargetCueAlphaKey]];

            if (trial.correctLoc == kAttend0) {
                [self.cueSpot setAzimuthDeg:self.gabor0.azimuthDeg elevationDeg:self.gabor0.elevationDeg];
            }
            if (trial.correctLoc == kAttend1) {
                [self.cueSpot setAzimuthDeg:self.gabor1.azimuthDeg elevationDeg:self.gabor1.elevationDeg];
            }
            [enableArray addObject:self.cueSpot];
        }
        [task.stimController atomicEnable:enableArray];
    }
    else if (!state && self.gaborOn) {
        self.gaborOn = NO;
        [self.gabor0 offAtNextFrame];
        [self.gabor1 offAtNextFrame];
        [self.cueSpot offAtNextFrame];
        [self.nullStimulus offAtNextFrame];
    }
}

- (void)setTargetSpots:(BOOL)state;
{
    LLFixTarget *wrongTarget, *correctTarget;

//    self.targetSpot.state = state;
//    self.nonTargetSpot.state = state;
    if (state && !self.targetsOn) {
        self.targetsOn = YES;
        correctTarget = (trial.nonTargetTrial) ? self.nonTargetSpot : self.targetSpot;
        wrongTarget = (trial.nonTargetTrial) ? self.targetSpot : self.nonTargetSpot;
        correctTarget.foreColor = [correctTarget.foreColor colorWithAlphaComponent:1.0];
        wrongTarget.foreColor = [wrongTarget.foreColor colorWithAlphaComponent:[[NSUserDefaults standardUserDefaults]
                                                                               floatForKey:kSDSWrongTargetAlphaKey]];
        [task.stimController atomicEnable:[NSArray arrayWithObjects:self.targetSpot, self.nonTargetSpot, nil]];
    }
    else if (!state && self.targetsOn) {
        self.targetsOn = NO;
        [self.targetSpot offAtNextFrame];
        [self.nonTargetSpot offAtNextFrame];
    }
}

- (void)setFixSpot:(BOOL)state;
{
    if (state && !self.fixOn) {
        self.fixOn = YES;
        self.stimFrame = 0;
        self.fixTarget.onFrame = 0;
        self.fixTarget.offFrame = -1;
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixTarget]];
    }
    else if (!state && self.fixOn) {
        self.fixOn = NO;
        [self.fixTarget offAtNextFrame];
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    self.stimSequenceUnderway = NO;
    [self setFixSpot:NO];
    [self setTargetSpots:NO];
    [self setGabors:NO stimType:self.stimType cueForeColor:nil];
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindStimuli;
{
    [self.cueSpot unbindValues];
    [self.fixTarget unbindValues];
    [self.gabor0 unbindValues];
    [self.gabor1 unbindValues];
    [self.nonTargetSpot unbindValues];
    [self.targetSpot unbindValues];
}

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

@end
