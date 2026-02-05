/*
SDTStimuli.m
Stimulus generation for SignalDetection5
February 6, 2017 JHRM
*/

#import "SDT.h"
#import "SDTStimuli.h"
#import "SDTUtilities.h"
#import <Lablib/LLVisualStimParams.h>

#define kNumLocations       2
#define kStimulusMonitorID  @"SignalDetection5 Stimulus"

@interface SDTStimuli()

@property BOOL abortSequence;
@property long fixOffDelayMS;
@property LLNullStimulus *gate;
@property LLNullStimulus *opto;
@property BOOL sequenceActive;
@property long stimFrame;
@property StimTypes stimType;
@property NSArray *stimulusArray;
@property long targetSpotDelayMS;
@property double trialStartTimeS;

@end

float originalDirDeg0, originalDirDeg1;
StimFrames stimFrames;

@implementation SDTStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
    stimList = nil;
    _fixSpot = nil;
    _gabors = nil;
    _gate = nil;
    _targetSpot = nil;
    _nonTargetSpot = nil;
    _cueSpot = nil;
    _monitor = nil;
}

- (void)doCueSettings;
{
    [self.cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
    [self.fixSpot runSettingsDialog];
}

- (void)doGabor0Settings;
{
    [self.gabors[0] runSettingsDialog];
}

- (void)doGabor1Settings;
{
    [self.gabors[1] runSettingsDialog];
}

- (void)dumpStimList;
{
    long stim;
    
    NSLog(@"SDT:      Dir0   Dir1");
    for (stim = kSampleStim; stim < kStimTypes; stim++) {
        NSLog(@"SDT: %4ld:\t%3.0f \t%3.0f\n", stimDescs[stim].stimType, stimDescs[stim].directionDeg[0],
                                stimDescs[stim].directionDeg[1]);
    }
    NSLog(@"\n");
}

- (void)fixSpotOn;
{
    self.fixSpot.onFrame = 0;
    self.fixSpot.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
    [task.dataDoc putEvent:@"fixOn"];
    [task.digitalOut outputEventName:@"fixOn" withData:trialCounter];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDTPlaySoundsKey]) {
        [task playSoundNamed:@"fixon"];
    }
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (!self.sequenceActive) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        if ([[task.dataController nameOfDeviceForDataOfType:@"photodiode"] isEqualToString:@"Synthetic"]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
        _fixSpot.offFrame = _fixSpot.frameCounter + stimFrames.fixOffFrame;
    }
    else {
        if ((self.stimFrame >= stimFrames.sampleOnFrame && self.stimFrame < stimFrames.sampleOffFrame) ||
                    (self.stimFrame >= stimFrames.testOnFrame && self.stimFrame < stimFrames.testOffFrame) ||
                    self.stimFrame == stimFrames.targetsOnFrame) {
            [self.monitor recordEvent];
        }
        else {
            [self.monitor advanceTime];
        }
    }
    for (long index = 0; index < states.count; index++) {
        stimState = ((NSNumber *)states[index]).longValue;
        if (stimState & kStimOn) {
            NSLog(@"SDT: *** Frame %ld: Object: %@ ON frame", self.stimFrame,
                  ((LLVisualStimulus *)stimuli[index]).stimName);
        }
        if (stimState & kStimOff) {
            NSLog(@"SDT:  *** Frame %ld: Object: %@ OFF frame", self.stimFrame,
                  ((LLVisualStimulus *)stimuli[index]).stimName);
        }
        if (stimuli[index] == self.gabors[kAttend0]) {
            if (stimState & kStimOn) {
                [task.digitalOut outputEventName:@"stimulusOn" withData:_stimType];
                [task.dataDoc putEvent:@"stimulusOn" withData:&_stimType];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulus" withData:&stimDescs[self.stimType]];
                if (self.stimType == kSampleStim) {
                    [task.digitalOut outputEventName:@"pulseTrainOn" withData:0];
                    [[task dataDoc] putEvent:@"laserOn"];
                }
                else if (self.stimType == kTestStim) {
                    [task.dataDoc putEvent:@"targetSpotDelayMS" withData:&_targetSpotDelayMS];
                }
            }
            if (stimState & kStimOff) {
                [task.digitalOut outputEventName:@"stimulusOff" withData:_stimType];
                [task.dataDoc putEvent:@"stimulusOff" withData:&_stimType];
                [task.dataDoc putEvent:@"stimulusOffTime"];
                if (self.stimType == kSampleStim) {
                    [task.dataDoc putEvent:@"postSample"];
                    self.stimType = kTestStim;
                }
            }
        }
        else if (stimuli[index] == self.targetSpot) {
            if (stimState & kStimOn) {
                //[task.digitalOut outputEventName:@"targetOn" withData:0];
                [task.dataDoc putEvent:@"targetSpots"];
                [task.dataDoc putEvent:@"tooFast"];
                [task.dataDoc putEvent:@"fixOffDelayMS" withData:&_fixOffDelayMS]; //
                
                NSArray *names = [NSArray arrayWithObjects:@"targetOn", @"azimuth", @"elevation", @"radius", nil];
                float data[] = {!trial.nonTargetTrial, _targetSpot.azimuthDeg, _targetSpot.elevationDeg, _targetSpot.outerRadiusDeg,};
                [task.digitalOut outputEventNames:names withData:data];
                
            }
        }
        else if (stimuli[index] == self.fixSpot) {
            if (stimState & kStimOff) {
                [task.behaveMonitor markTargetOn];
                [task.digitalOut outputEventName:@"fixOff" withData:trialCounter];
                [task.dataDoc putEvent:@"fixOff"];
                [task.dataDoc putEvent:@"react"];
            }
        }
        else if (stimuli[index] == self.opto) {
            if (stimState & kStimOn) {
                [task.dataController startScanOfType:kAnalogOutputType];
                if ([[NSUserDefaults standardUserDefaults] boolForKey:@"SDTDoLaserGate"]) {
                    [task.dataController shutter:kShutterOpen];
                }
            }
            else if (stimState & kStimOff) {
                [task.dataController shutter:kShutterClosed];
            }
        }
    }
    self.stimFrame++;
    if (self.abortSequence) {
        self.sequenceActive = self.abortSequence = NO;
    }
}

- (LLGabor *)gaborAtLocation:(Location)loc;
{
    return (loc >= kAttend0 && loc < kLocations) ? self.gabors[loc] : nil;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    self.monitor = [[LLIntervalMonitor alloc] initWithID:kStimulusMonitorID
                                         description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / task.stimController.frameRateHz];
    stimList = [[NSMutableArray alloc] init];

    // Create and initialize the visual stimuli
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    stimDesc.type = kGabor;
    stimDesc.name = nil;
    _gabors = [[NSMutableArray alloc] init];
    for (long g = 0; g < kNumLocations; g++) {
        LLGabor *theGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
        theGabor.achromatic = YES;
        [theGabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"SDT%ld", g]];
        theGabor.stimName = [NSString stringWithFormat:@"Gabor %ld", g];
        [_gabors addObject:theGabor];
    }
    stimDesc.type = kNullStimulus;
    stimDesc.name = @"Opto";
    _opto = (LLNullStimulus *)[task.stimController newVisualStimulus:stimDesc];
    stimDesc.type = kFixTarget;
    stimDesc.name = @"Fix Spot";
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"SDTFix"];
    stimDesc.name = @"Target Spot";
    _targetSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_targetSpot bindValuesToKeysWithPrefix:@"SDTTarg"];
    stimDesc.name = @"NonTarget Spot";
    _nonTargetSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_nonTargetSpot bindValuesToKeysWithPrefix:@"SDTNonTarg"];
    stimDesc.name = @"Cue Spot";
    _cueSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_cueSpot bindValuesToKeysWithPrefix:@"SDTCue"];
    _stimulusArray = [NSArray arrayWithObjects:_gabors[0], _gabors[1], _opto, _cueSpot, _targetSpot,
                      _nonTargetSpot, nil];
    return self;
}

- (void)makeStimuli:(TrialDesc *)pTrial; // assigning properties, but not actually drawing until 'doOneStimType'
{
    long stim, loc, jitterPC;
    float baseOri;
    PulseTrainData *pTrain;
    
    float frameRateHz = task.stimController.frameRateHz;
    
    // set up for number of display frames
    long sampleFrames = ceil([task.defaults integerForKey:kSDTSampleMSKey] / 1000.0 * frameRateHz);
    long sampleJitterFrames = round(sampleFrames / 100.0 * [task.defaults integerForKey:kSDTStimJitterPCKey]);
    if (sampleJitterFrames > 0) {                                   // only sample stimuli have jitter
        sampleFrames += (rand() % (sampleJitterFrames + 1));
    }
    stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames);
    stimDescs[kTestStim].stimFrames = MAX(1, ceil([task.defaults integerForKey:kSDTTestMSKey] / 1000.0 * frameRateHz));

    for (loc = 0; loc < kLocations; loc++) {
        stimDescs[kSampleStim].isTarget[loc] = NO;                      // sample is never a target
        stimDescs[kTestStim].isTarget[loc] = ((loc == pTrial->correctLoc) && !pTrial->nonTargetTrial);
        baseOri = (self.gabors[loc]).directionDeg;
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
    stimDescs[kTestStim].gaborStartFrame = 0;
    stimDescs[kTestStim].gaborEndFrame = stimDescs[kTestStim].stimEndFrame = stimDescs[kTestStim].stimFrames;

    // Configure for optogenetic stimulation.  We always run the laser, even when there is no stim.
    // This ensures that the shutter noise is there on every trial. The laser power is set to zero when
    // there is to be no stimulation.
    stimDescs[kSampleStim].doLaser = YES;
    stimDescs[kTestStim].doLaser = NO;      // We never stimulate on the test stimuli
    NSLog(@"SDT: *****************************");
    NSLog(@"SDT:  laserPower %.3f mW", pTrial->laserPowerMW);
    pTrain = [SDTUtilities opticalTrainParameters:pTrial->laserPowerMW];

    // Compute all stimulus transition frames. Frame zero might be sampleOn or OptoOn, depending on
    // kSDTDelayFromSampleMSKey.  The optoOn frame marks the time when the gate (shutter) is opened and the AO
    // scan (laser command) is started. The first laser pulse might be offset by any number of milliseconds from
    // the sampleOn frame. To allow this, the AO includes enough front-padding to delay the first pulse through
    // the gate, plus any extra time that is needed for the alignment with sampleOn. This means that the timing
    // of the first pulse is typically not aligned with a frame randering, and cannot be marked using that mechanism.
    float frameDurMS = 1000.0 / frameRateHz;
    long gatePorchMS = (pTrain->doGate) ? pTrain->gatePorchMS : 0;
    long sampleToOptoDelayMS = [task.defaults integerForKey:kSDTDelayFromSampleMSKey] - gatePorchMS;
    stimFrames.optoOnFrame = ceil(sampleToOptoDelayMS / frameDurMS);
    if (stimFrames.optoOnFrame >= 0) {
        NSLog(@"SDT:  laser follows gabor");
        stimFrames.sampleOnFrame = 0;
    }
    else {
        NSLog(@"SDT:  gabor follows laser");
        stimFrames.sampleOnFrame = -stimFrames.optoOnFrame;
        stimFrames.optoOnFrame = 0;
    }
    stimFrames.optoOffFrame = stimFrames.optoOnFrame + ceil(pTrain->durationMS / frameDurMS) +
        2 * ceil(gatePorchMS / frameDurMS);
    stimFrames.sampleOffFrame = stimFrames.sampleOnFrame + stimDescs[kSampleStim].stimFrames;
    long interstimMS = [task.defaults integerForKey:kSDTInterstimMSKey];
    if ((jitterPC = [task.defaults integerForKey:kSDTInterstimJitterPCKey]) > 0) {
        interstimMS *= 1.0 + (rand() % jitterPC) / 100.0;
    }
    stimFrames.testOnFrame = stimFrames.sampleOffFrame + ceil(interstimMS / frameDurMS);
    stimFrames.testOffFrame = stimFrames.testOnFrame + stimDescs[kTestStim].stimFrames;
    if ((self.targetSpotDelayMS = [task.defaults integerForKey:kSDTTargetSpotDelayMSKey]) > 0) {
        if ((jitterPC = [task.defaults integerForKey:kSDTTargetSpotDelayJitterPCKey]) > 0) {
            long targetSpotDelayJitterMS = round((self.targetSpotDelayMS * jitterPC) / 100.0);
            _targetSpotDelayMS += rand() % (targetSpotDelayJitterMS + 1);
        }
    }
    stimFrames.targetsOnFrame = stimFrames.testOnFrame + ceil(self.targetSpotDelayMS / frameDurMS);
    if ((self.fixOffDelayMS = [task.defaults integerForKey:kSDTFixOffDelayMSKey]) > 0) {
        if ((jitterPC = [task.defaults integerForKey:kSDTFixOffDelayJitterPCKey]) > 0) {
            long fixOffDelayJitterMS = round((self.fixOffDelayMS * jitterPC) / 100.0);
            _fixOffDelayMS += rand() % (fixOffDelayJitterMS + 1);
        }
    }
    stimFrames.fixOffFrame = stimFrames.targetsOnFrame + ceil(self.fixOffDelayMS / frameDurMS);
    stimDescs[kSampleStim].gaborStartFrame = stimFrames.sampleOnFrame;
    stimDescs[kSampleStim].gaborEndFrame = stimFrames.sampleOffFrame;
    stimDescs[kSampleStim].laserGateMS = gatePorchMS;
    stimDescs[kSampleStim].laserStartFrame = stimFrames.optoOnFrame + gatePorchMS / frameDurMS;
    stimDescs[kSampleStim].stimEndFrame = MAX(stimFrames.sampleOffFrame, stimFrames.optoOffFrame);
    stimDescs[kTestStim].laserStartFrame = stimDescs[kTestStim].laserGateMS = 0;
    
    [task.dataController setupAOTrain:pTrain];
    [task.dataDoc putEvent:@"pulseTrainData" withData:(Ptr)pTrain];

    NSLog(@"SDT:  optoStartFrame: %ld, gateDurMS: %ld", stimFrames.optoOnFrame, gatePorchMS);
    NSLog(@"SDT:  frames: gabor start %ld end %ld (%.1f ms)", stimDescs[kSampleStim].gaborStartFrame,
          stimDescs[kSampleStim].gaborEndFrame,
          (stimDescs[kSampleStim].gaborEndFrame - stimDescs[kSampleStim].gaborStartFrame) * frameDurMS);
    NSLog(@"SDT:  frames: opto start %ld end %ld (%.1f ms)", stimFrames.optoOnFrame, stimFrames.optoOffFrame,
          (stimFrames.optoOffFrame - stimFrames.optoOnFrame) * frameDurMS);
    NSLog(@"SDT:  frames: laser start on or during frame %ld (dur %ld ms)", stimDescs[kSampleStim].laserStartFrame, pTrain->durationMS);
    NSLog(@"SDT:  frames: stim end %ld (%.1f ms)", stimDescs[kSampleStim].stimEndFrame,
          stimDescs[kSampleStim].stimEndFrame * frameDurMS);
    NSLog(@"SDT: *****************************");
}

- (void)startStimSequence;
{
    if (self.sequenceActive) {
        return;
    }
    long indOriStep0 = rand() % 36;
    long indOriStep1;
    do {
        indOriStep1 = rand() % 36;
    //} while (indOriStep1 == indOriStep0 || labs(indOriStep1 - indOriStep0) == 18);
    } while ( labs(indOriStep1 - indOriStep0) < 2 ); // The difference between Gabor base orientations are set to be >=15 deg
    originalDirDeg0 = 5 * indOriStep0; // To randomize base orientations every trial in steps of 5 deg
    originalDirDeg1 = 5 * indOriStep1;
    NSLog(@"SDT: %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%");
    for (long g = 0; g < kLocations; g++) {
        NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
        for (StimTypes s = kSampleStim; s < kStimTypes; s++) {
            LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
            stimParams.onFrame = (s == kSampleStim) ? stimFrames.sampleOnFrame : stimFrames.testOnFrame;
            stimParams.offFrame = (s == kSampleStim) ? stimFrames.sampleOffFrame : stimFrames.testOffFrame;
            stimParams.directionDeg = stimDescs[s].directionDeg[g];
            stimParams.contrast = stimDescs[s].contrastPC[g] / 100.0;
            [gaborStimList addObject:stimParams];
        }
        [(self.gabors[g]) setStimSequence:gaborStimList];
    }
    self.opto.onFrame = stimFrames.optoOnFrame;
    self.opto.offFrame = stimFrames.optoOffFrame;
    self.cueSpot.onFrame = stimFrames.sampleOnFrame;
    self.cueSpot.offFrame = stimFrames.sampleOffFrame;
    _targetSpot.onFrame = _nonTargetSpot.onFrame = stimFrames.targetsOnFrame;
    _targetSpot.offFrame = _nonTargetSpot.offFrame = -1;
    float wrongTargetAlpha = [[NSUserDefaults standardUserDefaults] floatForKey:kSDTWrongTargetAlphaKey];
    float targetSpotAlpha = (trial.nonTargetTrial) ? wrongTargetAlpha : 1.0;
    float nonTargetSpotAlpha = (trial.nonTargetTrial) ? 1.0 : wrongTargetAlpha;
    NSData *targetSpotData = [[NSUserDefaults standardUserDefaults] objectForKey:@"SDTTargTarget SpotForeColor"];
    NSColor *targetSpotColor = [NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:targetSpotData
                                                     error:nil];
    NSData *nonTargetSpotData = [[NSUserDefaults standardUserDefaults] objectForKey:@"SDTNonTargNonTarget SpotForeColor"];
    NSColor *nonTargetSpotColor = [NSKeyedUnarchiver unarchivedObjectOfClass:[NSColor class] fromData:nonTargetSpotData
                                                     error:nil];
    [_targetSpot directSetForeColor:[targetSpotColor colorWithAlphaComponent:targetSpotAlpha]];
    [_nonTargetSpot directSetForeColor:[nonTargetSpotColor colorWithAlphaComponent:nonTargetSpotAlpha]];
    self.stimFrame = 0;
    self.stimType = kSampleStim;
    self.abortSequence = NO;
    self.sequenceActive = YES;
    
    NSArray *names = [NSArray arrayWithObjects: @"azimuth", @"elevation", @"orientation", @"spatialFreq", @"sigma",
                      @"azimuth", @"elevation", @"orientation", @"spatialFreq", @"sigma",
                      @"orientation",  @"orientation", nil];
    float data[] = {_gabors[kAttend0].azimuthDeg, _gabors[kAttend0].elevationDeg, stimDescs[kSampleStim].directionDeg[kAttend0],
    _gabors[kAttend0].spatialFreqCPD, _gabors[kAttend0].sigmaDeg,
        _gabors[kAttend1].azimuthDeg, _gabors[kAttend1].elevationDeg, stimDescs[kSampleStim].directionDeg[kAttend1],
        _gabors[kAttend1].spatialFreqCPD, _gabors[kAttend1].sigmaDeg,
        stimDescs[kTestStim].directionDeg[kAttend0], stimDescs[kTestStim].directionDeg[kAttend1]};
    [task.digitalOut outputEventNames:names withData:data];
    
    
    [task.stimController atomicEnable:_stimulusArray photodiodeFrame:stimDescs[kSampleStim].laserStartFrame];
}

// Stop on-going stimulation and clear the display
- (void)stopAllStimuli;
{
    [task.dataController shutter:kShutterClosed];
    [task.stimController disable:[NSArray arrayWithObject:self.fixSpot]];
    if (self.sequenceActive) {
        [task.stimController disable:self.stimulusArray];
        self.abortSequence = YES;
        while (self.sequenceActive) {};
        self.abortSequence = NO;
    }
    [_gabors[0] directSetDirectionDeg:originalDirDeg0];    // restore gabor directions
    [_gabors[1] directSetDirectionDeg:originalDirDeg1];
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindStimuli;
{
    [_cueSpot unbindValues];
    [_fixSpot unbindValues];
    [_nonTargetSpot unbindValues];
    [_targetSpot unbindValues];
    [_gabors[0] unbindValues];
    [_gabors[1] unbindValues];
}

@end
