/*
IDRStimuli.m
Stimulus generation for IDReadout
March 29, 2003 JHRM
*/

#import "IDR.h"
#import "IDReadout.h"
#import "IDRStimuli.h"
#import "IDRUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLDotProbDist.h>
#import <Lablib/LLRDKMixture.h>

#define kStimulusMonitorID      @"IDReadout Stimulus"

static inline long mod360(long x) {             // handles positive or negative degrees to get values [0-359]
    return ((x % 360) + 360) % 360;
}
@interface IDRStimuli()

@property long prefCohPC;
@property long probeCohPC;
@property (readonly, strong) LLFixTarget *decFixSpot;
@property (readonly, strong) LLFixTarget *incFixSpot;
@end

@implementation IDRStimuli
{
    BOOL abortStimuli;
    NSMutableArray *dotsFuncArray;
    NSMutableData *noiseTimesMS[kNumSides];
    NSMutableData *noisePrefCohPC[kNumSides];
    NSMutableData *noiseProbeCohPC[kNumSides];
    float currentAziDeg;
    float currentEleDeg;
    RDKData *dotsData[kNumSides];
    BOOL photodiode;
    BOOL stimActive;
    NSArray *stimArray;
    long stimFrame;
}

- (void) dealloc;
{
    [IDRTask.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)doFixSpotSettings:(ChangeType)changeType;
{
    LLFixTarget *fixSpot = (changeType == kDecChange) ? self.decFixSpot : self.incFixSpot;
    [fixSpot runSettingsDialog];
}

// Display the target for while after the animal has made its choice
- (void)displayTarget;
{
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDRTargetViewMSKey];
    
    if (targetOnMS <= 0 || stimActive || self.targetView) {
        return;
    }
    LLFixTarget *theTarget = _targetSpots[IDRTask.trial.changeSide];
    theTarget.onFrame = 0;
    theTarget.offFrame = targetOnMS / 1000.0 * IDRTask.stimController.frameRateHz;
    [IDRTask.stimController atomicEnable:[NSArray arrayWithObject:theTarget] photodiodeFrame:0];
    self.targetView = YES;
}

- (RDKData *)dotsData:(DotsSide)dotsSide;
{
    return dotsData[dotsSide];
}

- (void)fixSpotAlpha:(float)alpha;
{
    LLFixTarget *fixSpot = (IDRTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
}

- (void)fixSpotOn:(float)alpha;
{
    IDRTask.behaveMonitor.diodeDelayMS = 0;
    LLFixTarget *fixSpot = (IDRTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
    fixSpot.onFrame = 0;
    fixSpot.offFrame = -1;
    IDRTask.behaveMonitor.fixWindow.fillMode = kFillAlways;
    [IDRTask.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    // First check whether we are in the optional target display at the end of a trial
    if (self.targetView) {
        for (long index = 0; index < states.count; index++) {
            if (stimuli[index] == _targetSpots[IDRTask.trial.changeSide]) {
                long stimState = ((NSNumber *)states[index]).longValue;
                if (stimState & kStimOff) {
                    self.targetView = NO;
                    break;
                }
            }
        }
        return;
    }
   if (!stimActive) {
        return;
    }
    if (abortStimuli) {
        [IDRTask.stimController disable:stimArray];
        stimActive = abortStimuli = self.targetsOn = self.targetView = NO;
        return;
    }
    if (stimFrame == 0) {
        [_monitor reset];
        if (!photodiode) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - _trialStartTimeS) * 1000;
            [IDRTask.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else  {
        [_monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        long stimState = ((NSNumber *)states[index]).longValue;
        if (stimuli[index] == _dots[kRFDots]) {
            if (stimState & kStimOn) {
                [IDRTask.behaveMonitor markPrestimStart];
                [IDRTask.dataDoc putEvent:@"dotsOn" withData:&stimFrame];
                [IDRTask.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                [IDRTask.digitalOut outputEventName:@"stimulusOn" withData:stimFrame];
            }
            if (stimState & kStimOff) {
                [IDRTask.dataDoc putEvent:@"stimulusOff" withData:&stimFrame];
                [IDRTask.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                [IDRTask.digitalOut outputEventName:@"stimulusOff" withData:stimFrame];
            }
        }
        if (stimState & kStimChangeStart) {                     // coherence step (from dots only)
            [IDRTask.dataDoc putEvent:@"dotCohStepFrame" withData:&stimFrame];
        }
        if (stimuli[index] == _targetSpots[kRFDots] && stimState & kStimOn) {
            [IDRTask.behaveMonitor markTargetOn];
            IDRTask.respWindows[kRFDots].fillMode = IDRTask.respWindows[kOppDots].fillMode = kFillAlways;
            long changeSide = IDRTask.trial.changeSide;
            [IDRTask.dataDoc putEvent:@"targetsOn" withData:&changeSide];
            [IDRTask.digitalOut outputEventName:@"targetOn" withData:changeSide];
            self.targetsOn = YES;
        }
    }
    stimFrame++;
}

- (instancetype)init;
{
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:kStimulusMonitorID  description:@"Stimulus frame intervals"];
    [IDRTask.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / IDRTask.stimController.frameRateHz];
    stimActive = NO;

    // Create and initialize the visual stimuli
    VisualStimDesc dotsStimDesc = {.name = @"RFDots", .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    VisualStimDesc targStimDesc = {.name = @"0Target", .type = kFixTarget, .owner = (id<LLVisualStimOwner>)self,
                                                                        .renderLayer = 1};
    NSMutableArray *dotArray = [[NSMutableArray alloc] init];
    NSMutableArray *targArray = [[NSMutableArray alloc] init];
    for (DotsSide d = kRFDots; d < kNumSides; d++) {
        dotsStimDesc.type = kRDKMixture;
        LLRDKMixture *mixtureDots = (LLRDKMixture *)[IDRTask.stimController newVisualStimulus:dotsStimDesc];
        [mixtureDots bindValuesToKeysWithPrefix:@"IDR"];
        [mixtureDots unbind:kLLCoherenceKey];               // don't allow conflicts with coherence
        [mixtureDots unbind:kLLDirectionDegKey];            // don't allow conflicts with dialog pref dir setting
        [mixtureDots unbind:kLLRandomSeedKey];              // don't allow conflicts with dialog random seed

        LLFixTarget *target = (LLFixTarget *)[IDRTask.stimController newVisualStimulus:targStimDesc];
        [target bindValuesToKeysWithPrefix:@"IDR"];
        [target unbind:kLLAzimuthDegKey];
        [target unbind:kLLElevationDegKey];
        
        if (d == kOppDots) {
            mixtureDots.stimName = @"OppDots";                 // use distinct names for reporting after binding
            target.stimName = @"1Target";
        }
        dotsData[d] = [mixtureDots dotsData];
        [dotArray addObject:mixtureDots];
        [targArray addObject:target];
    }
    _dots = [NSArray arrayWithArray:dotArray];
    _targetSpots = [NSArray arrayWithArray:targArray];
    stimArray = [NSArray arrayWithObjects:_dots[kRFDots], _dots[kOppDots], _targetSpots[kRFDots],
                                                                    _targetSpots[kOppDots], nil];
    currentAziDeg = ((LLRDK *)_dots[kRFDots]).azimuthDeg;
    currentEleDeg = ((LLRDK *)_dots[kRFDots]).elevationDeg;

    // Create the fix and target spots
    targStimDesc.name = @"Inc";
    _incFixSpot = (LLFixTarget *)[IDRTask.stimController newVisualStimulus:targStimDesc];
    [_incFixSpot bindValuesToKeysWithPrefix:@"IDR"];
    targStimDesc.name = @"Dec";
    _decFixSpot = (LLFixTarget *)[IDRTask.stimController newVisualStimulus:targStimDesc];
    [_decFixSpot bindValuesToKeysWithPrefix:@"IDR"];
    
    return self;
}

- (void)loadArrays:(long)dotSide baseCoh:(long)baseCoh prefDirDeg:(long)prefDirDeg timeMS:(long)timeMS
          speedDPS:(float)speedDPS stimCohStep:(BOOL)stimStep;
{
    float mix[kNumDegBins];

    long probeOffsetDeg = [IDRTask.defaults floatForKey:kIDRProbeDirDegKey];
    long prefNoisePC = [IDRTask.defaults integerForKey:kIDRPrefCohNoisePCKey];
    long probeNoisePC = [IDRTask.defaults integerForKey:kIDRProbeCohNoisePCKey];
    // If this is a base coherence step, and not a coherence noise change, save the signs for the fake monkey
    // and do not advance the coherence noise to new values
    if (!stimStep) {            // we don't advance the coherence noise if this is the stimulus coherence step
        self.prefCohPC = (1 - (LLRandom() % 2) * 2) * prefNoisePC;
        self.probeCohPC = (1 - (LLRandom() % 2) * 2) * probeNoisePC;
    }
    [noisePrefCohPC[dotSide] appendBytes:&_prefCohPC length:sizeof(long)];
    [noiseProbeCohPC[dotSide] appendBytes:&_probeCohPC length:sizeof(long)];
    [noiseTimesMS[dotSide] appendBytes:&timeMS length:sizeof(long)];
    
    // Insert the noises, calculate the remaining probabillity and spread it across all bins except prefDir
    for (long index = 0; index < kNumDegBins; index++) {
        mix[index] = 0;
    }
    long offPos = mod360(prefDirDeg + probeOffsetDeg);
    long offNeg = mod360(prefDirDeg - probeOffsetDeg);
    mix[prefDirDeg] = (baseCoh + self.prefCohPC) / 100.0;
    mix[offPos] = mix[offNeg] = (probeNoisePC + self.probeCohPC) / 100.0;
    float adjCoh = (1.0 - mix[prefDirDeg] - mix[offPos] - mix[offNeg]) / (kNumDegBins - 1);
    for (long degIndex = 0; degIndex < kNumDegBins; degIndex++) {
        if (degIndex != prefDirDeg) {
            mix[degIndex] += adjCoh;
        }
    }
    [dotsFuncArray addObject:[LLDotFuncStep stepWithTimeMS:timeMS probByDeg:mix speedDPS:speedDPS]];
}

- (void)makeDotsFunctionForSide:(long)dotSide;
{
    long dotDirDeg = self.dots[dotSide].directionDeg;
    dotsFuncArray = [NSMutableArray new];
    noiseTimesMS[dotSide] = [NSMutableData new];
    noisePrefCohPC[dotSide] = [NSMutableData new];
    noiseProbeCohPC[dotSide] = [NSMutableData new];

    if (!IDRTask.trial.cohNoise) {
        // When there's no coherence noise make empty noise arrays
        long noData = 0;
        [noisePrefCohPC[dotSide] appendBytes:&noData length:sizeof(long)];
        [noiseProbeCohPC[dotSide] appendBytes:&noData length:sizeof(long)];
        [noiseTimesMS[dotSide] appendBytes:&noData length:sizeof(long)];
        
        // Specify the base noise function (for either side)
        dotsFuncArray = [NSMutableArray arrayWithObject:[LLDotFuncStep stepWithTimeMS:0
                        probByDeg:[LLDotProbDist probDistCohPC:IDRTask.trial.baseCohPC cohDirDeg:dotDirDeg]]];

        // For the change side, add the step
        if (dotSide == IDRTask.trial.changeSide) {
            float speedFactor = ((IDRTask.trial.changeIndex == kDecChange) ?
                                [IDRTask.defaults floatForKey:kIDRDecSpeedCueKey] :
                                1.0 / [IDRTask.defaults floatForKey:kIDRIncSpeedCueKey]);
            float changeSpeedDPS = self.dots[dotSide].speedDPS * speedFactor;
            [dotsFuncArray addObject:[LLDotFuncStep stepWithTimeMS:IDRTask.trial.preStepMS
                probByDeg:[LLDotProbDist probDistCohPC:IDRTask.trial.stepCohPC cohDirDeg:dotDirDeg]
                speedDPS:changeSpeedDPS]];
        }
        self.dots[dotSide].dotsFunction = dotsFuncArray;
        self.prefNoiseSign = self.probeNoiseSign = 0;         // no noise on the change stimulus
        return;
    }

    // If there is coherence noise, create the noise function
    float videoFrameMS = 1000.0 / IDRTask.stimController.frameRateHz;
    long noisePeriodVFrames = round(IDRTask.trial.cohNoiseFrameMS / videoFrameMS);
    float noisePeriodMS = noisePeriodVFrames * videoFrameMS;
    long noisePhaseMS = (LLRandom() % noisePeriodVFrames) * videoFrameMS;
    float speedDPS = self.dots[dotSide].speedDPS;
    BOOL changeSide = dotSide == IDRTask.trial.changeSide;
    long baseCohPC = IDRTask.trial.baseCohPC;
    [self loadArrays:dotSide baseCoh:baseCohPC prefDirDeg:dotDirDeg timeMS:0 speedDPS:speedDPS stimCohStep:NO];
    long frameTimeMS = noisePhaseMS + 1;                        // first noise transition is at t > 0 ms
    BOOL noiseSignSet = NO;
    while (frameTimeMS < IDRTask.trial.preStepMS + IDRTask.trial.stepMS) {
        // If we have reached the step, insert that change
        if (changeSide && frameTimeMS >= IDRTask.trial.preStepMS) {
            baseCohPC = IDRTask.trial.stepCohPC;
            speedDPS *= ((IDRTask.trial.changeIndex == kDecChange) ? [IDRTask.defaults floatForKey:kIDRDecSpeedCueKey] :
                         1.0 / [IDRTask.defaults floatForKey:kIDRIncSpeedCueKey]);
            // If the noise frame isn't on the same video frame, post the step change as an extra change. Otherwise,
            // the change in dotsBaseCoh will appear with the next noise frame change.
            if (frameTimeMS - IDRTask.trial.preStepMS >= videoFrameMS) {
                [self loadArrays:dotSide baseCoh:baseCohPC prefDirDeg:dotDirDeg timeMS:IDRTask.trial.preStepMS
                        speedDPS:speedDPS stimCohStep:YES];
            }
            changeSide = NO;                    // no more changes to do on this side
        }
        // record the sign of the noises for the fake monkey
        if (!noiseSignSet && frameTimeMS >= IDRTask.trial.preStepMS + 100) {
            self.prefNoiseSign = (self.prefCohPC < 0) ? -1 : 1;
            self.probeNoiseSign = (self.probeCohPC < 0) ? -1 : 1;
            noiseSignSet = YES;
        }
        [self loadArrays:dotSide baseCoh:baseCohPC prefDirDeg:dotDirDeg timeMS:frameTimeMS speedDPS:speedDPS
             stimCohStep:NO];
        frameTimeMS += noisePeriodMS;
    }
    self.dots[dotSide].dotsFunction = dotsFuncArray;
}

-(void)makeStimuli;
{
    currentAziDeg = ((LLRDK *)_dots[kRFDots]).azimuthDeg;
    currentEleDeg = ((LLRDK *)_dots[kRFDots]).elevationDeg;
    long movieDurMS = IDRTask.trial.preStepMS + IDRTask.trial.stepMS;
    float dotAlpha = [IDRTask.defaults floatForKey:kIDRWrongDotsAlphaKey];
    long targetOnFrame = floor((movieDurMS + IDRTask.trial.targetDelayMS) / 1000.0 * IDRTask.stimController.frameRateHz);
    for (long d = kRFDots; d < kNumSides; d++) {
        LLRDK *theDots = _dots[d];
        theDots.onFrame = 0;
        theDots.offFrame = floor(movieDurMS / 1000.0 * IDRTask.stimController.frameRateHz);
        [theDots directSetDirectionDeg:[IDRTask.defaults floatForKey:kIDRPrefDirDegKey]];
        theDots.coherence = IDRTask.trial.baseCohPC / 100.0;
        LLFixTarget *theTargetSpot = _targetSpots[d];
        theTargetSpot.onFrame = targetOnFrame;
        theTargetSpot.offFrame = -1;
        if (d == kRFDots) {
            [theTargetSpot directSetAzimuthDeg:currentAziDeg elevationDeg:currentEleDeg];
        }
        else {
            [theDots directSetAzimuthDeg:-currentAziDeg elevationDeg:-currentEleDeg];
            [theTargetSpot directSetAzimuthDeg:-currentAziDeg elevationDeg:-currentEleDeg];
        }
        if (d != IDRTask.trial.changeSide) {
            [theDots directSetForeColor:[theDots.foreColor colorWithAlphaComponent:dotAlpha]];
            float targetAlpha = [IDRTask.defaults floatForKey:kIDRWrongTargetAlphaKey];
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:targetAlpha]];
        }
        else {
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:1.0]];
        }
        // Make the dots function
        [self makeDotsFunctionForSide:d];
        [theDots makeMovie:movieDurMS];
    }
}

- (NSData *)noisePrefCohsForSide:(DotsSide)side;
{
    return noisePrefCohPC[side];
}

- (NSData *)noiseProbeCohsForSide:(DotsSide)side;
{
    return noiseProbeCohPC[side];
}

- (NSData *)noiseTimesForSide:(DotsSide)side;
{
    return noiseTimesMS[side];
}

- (void)releaseStimuli;
{
    stimActive = NO;
    [self.decFixSpot unbindValues];
    [self.incFixSpot unbindValues];
    [self.dots makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    _decFixSpot = _incFixSpot = nil;
    _dots = nil;
}

- (float)roundedNoiseFrameMS;
{
    float videoPeriodMS = 1000.0 / IDRTask.stimController.frameRateHz;
    float noisePeriodMS = [IDRTask.defaults floatForKey:kIDRCohNoiseFrameMSKey];
    return MAX(2 * videoPeriodMS, ceil(noisePeriodMS / videoPeriodMS) * videoPeriodMS);
}

// Adjust the scaling of dot parameters if the eccentricity has changed
- (BOOL)scaleDots;
{
    float newAziDeg = [IDRTask.defaults floatForKey:kIDRDotsAziDegKey];
    float newEleDeg = [IDRTask.defaults floatForKey:kIDRDotsEleDegKey];
    BOOL change = (newAziDeg != currentAziDeg || newEleDeg != currentEleDeg);
    if (change) {
        if ([IDRTask.defaults boolForKey:kIDRScaleDotsKey]) {
            float currentEccDeg = sqrt(currentAziDeg * currentAziDeg + currentEleDeg * currentEleDeg);
            float newEccDeg = sqrt(newAziDeg * newAziDeg + newEleDeg * newEleDeg);
            float eccRatio = newEccDeg / currentEccDeg;
            // Both the RF and Opp dots are bounds to the same user defaults. We set the defaults to change both.
            LLRDKMixture *dots = _dots[kRFDots];
            [IDRTask.defaults setFloat:dots.radiusDeg * eccRatio forKey:kIDRDotsRadiusDegKey];
            [IDRTask.defaults setFloat:dots.dotDiameterDeg * eccRatio forKey:kIDRDotsDiameterDegKey];
            [IDRTask.defaults setFloat:dots.density / (eccRatio * eccRatio) forKey:kIDRDotsDensityKey];
        }
        currentAziDeg = newAziDeg;
        currentEleDeg = newEleDeg;
    }
    return change;
}

- (void)startStimuli;
{
    if (!stimActive) {
        
//        for (long d = 0; d < 2; d++) {
//            NSArray <LLDotFuncStep *> *fStepArray = self.dots[d].dotsFunction;
//            NSLog(@"Dots %ld, speedDPS: %.1f, dotFunction %p", d, self.dots[d].speedDPS, fStepArray);
//            for (LLDotFuncStep *s in fStepArray) {
//                NSLog(@"(%ld %.1f %.1f), ", s.timeMS, s.coherence, s.speedDPS);
//            }
//        }
        
        abortStimuli = self.targetsOn = self.targetView = NO;
        stimActive = YES;
        stimFrame = IDRTask.behaveMonitor.diodeDelayMS = 0;
        NSString *deviceName = [IDRTask.dataController nameOfDeviceForDataOfType:@"photodiode"];
        photodiode = !([deviceName isEqualToString:@"None"] || [deviceName isEqualToString:@"Synthetic"]);
        [IDRTask.stimController atomicEnable:stimArray photodiodeFrame:0];
    }
}

- (void)stopAllStimuli;
{
    [IDRTask.stimController disable:[NSArray arrayWithObjects:self.decFixSpot, self.incFixSpot, nil]];
    IDRTask.behaveMonitor.fixWindow.fillMode = kFillNever;
    IDRTask.respWindows[kRFDots].fillMode = IDRTask.respWindows[kOppDots].fillMode = kFillNever;

    if (stimActive) {
        abortStimuli = YES;
        while (stimActive) {};
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = IDRTask.stimController.viewportSize.x;
    theSize.height = IDRTask.stimController.viewportSize.y;
    return theSize;
}

@end
