/*
IDKStimuli.m
Stimulus generation for IDKernel
March 29, 2003 JHRM
*/

#import "IDK.h"
#import "IDKernel.h"
#import "IDKStimuli.h"
#import "IDKUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLRDKUniform.h>

#define kStimulusMonitorID      @"IDKernel Stimulus"

@interface IDKStimuli()

@property (readonly, strong) LLFixTarget *decFixSpot;
@property (readonly, strong) LLFixTarget *incFixSpot;

@end

@implementation IDKStimuli
{
    BOOL abortStimuli;
    NSMutableData *noiseTimesMS[kNumSides];
    NSMutableData *noiseCohPC[kNumSides];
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
    [IDKTask.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)doFixSpotSettings:(ChangeType)changeType;
{
    LLFixTarget *fixSpot = (changeType == kDecChange) ? self.decFixSpot : self.incFixSpot;
    [fixSpot runSettingsDialog];
}

// Display the target for while after the animal has made its choice
- (void)displayTarget;
{
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDKTargetViewMSKey];
    
    if (targetOnMS <= 0 || stimActive || self.targetView) {
        return;
    }
    LLFixTarget *theTarget = _targetSpots[IDKTask.trial.changeSide];
    theTarget.onFrame = 0;
    theTarget.offFrame = targetOnMS / 1000.0 * IDKTask.stimController.frameRateHz;
    [IDKTask.stimController atomicEnable:[NSArray arrayWithObject:theTarget] photodiodeFrame:0];
    self.targetView = YES;
}

- (RDKData *)dotsData:(DotsSide)dotsSide;
{
    return dotsData[dotsSide];
}

- (void)fixSpotAlpha:(float)alpha;
{
    LLFixTarget *fixSpot = (IDKTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
}

- (void)fixSpotOn:(float)alpha;
{
    IDKTask.behaveMonitor.diodeDelayMS = 0;
    LLFixTarget *fixSpot = (IDKTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
    fixSpot.onFrame = 0;
    fixSpot.offFrame = -1;
    IDKTask.behaveMonitor.fixWindow.fillMode = kFillAlways;
    [IDKTask.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    // First check whether we are in the optional target display at the end of a trial
    if (self.targetView) {
        for (long index = 0; index < states.count; index++) {
            if (stimuli[index] == _targetSpots[IDKTask.trial.changeSide]) {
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
        [IDKTask.stimController disable:stimArray];
        stimActive = abortStimuli = self.targetsOn = self.targetView = NO;
        return;
    }
    if (stimFrame == 0) {
        [_monitor reset];
        if (!photodiode) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - _trialStartTimeS) * 1000;
            [IDKTask.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else  {
        [_monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        long stimState = ((NSNumber *)states[index]).longValue;
        if (stimuli[index] == _dots[kRFDots]) {
            if (stimState & kStimOn) {
                [IDKTask.behaveMonitor markPrestimStart];
                [IDKTask.dataDoc putEvent:@"dotsOn" withData:&stimFrame];
                [IDKTask.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                [IDKTask.digitalOut outputEventName:@"stimulusOn" withData:stimFrame];
            }
            if (stimState & kStimOff) {
                [IDKTask.dataDoc putEvent:@"stimulusOff" withData:&stimFrame];
                [IDKTask.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                [IDKTask.digitalOut outputEventName:@"stimulusOff" withData:stimFrame];
            }
        }
        if (stimState & kStimChangeStart) {                     // coherence step (from dots only)
            [IDKTask.dataDoc putEvent:@"dotCohStepFrame" withData:&stimFrame];
        }
        if (stimuli[index] == _targetSpots[kRFDots] && stimState & kStimOn) {
            [IDKTask.behaveMonitor markTargetOn];
            IDKTask.respWindows[kRFDots].fillMode = IDKTask.respWindows[kOppDots].fillMode = kFillAlways;
            long changeSide = IDKTask.trial.changeSide;
            [IDKTask.dataDoc putEvent:@"targetsOn" withData:&changeSide];
            [IDKTask.digitalOut outputEventName:@"targetOn" withData:changeSide];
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
    [IDKTask.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / IDKTask.stimController.frameRateHz];
    stimActive = NO;

    // Create and initialize the visual stimuli
    VisualStimDesc dotsStimDesc = {.name = @"RFDots", .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    VisualStimDesc targStimDesc = {.name = @"0Target", .type = kFixTarget, .owner = (id<LLVisualStimOwner>)self,
                                                                        .renderLayer = 1};
    NSMutableArray *dotArray = [[NSMutableArray alloc] init];
    NSMutableArray *targArray = [[NSMutableArray alloc] init];
    for (DotsSide d = kRFDots; d < kNumSides; d++) {
        dotsStimDesc.type = kRDKUniform;
        LLRDK *cohDots = (LLRDKUniform *)[IDKTask.stimController newVisualStimulus:dotsStimDesc];
        [cohDots bindValuesToKeysWithPrefix:@"IDK"];
        [cohDots unbind:kLLCoherenceKey];               // don't allow conflicts with coherence
        [cohDots unbind:kLLDirectionDegKey];            // don't allow conflicts with dialog pref dir setting
        [cohDots unbind:kLLRandomSeedKey];              // don't allow conflicts with dialog random seed

        LLFixTarget *target = (LLFixTarget *)[IDKTask.stimController newVisualStimulus:targStimDesc];
        [target bindValuesToKeysWithPrefix:@"IDK"];
        [target unbind:kLLAzimuthDegKey];
        [target unbind:kLLElevationDegKey];
        
        if (d == kOppDots) {
            cohDots.stimName = @"OppDots";                 // use distinct names for reporting after binding
            target.stimName = @"1Target";
        }
        dotsData[d] = [cohDots dotsData];
        [dotArray addObject:cohDots];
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
    _incFixSpot = (LLFixTarget *)[IDKTask.stimController newVisualStimulus:targStimDesc];
    [_incFixSpot bindValuesToKeysWithPrefix:@"IDK"];
    targStimDesc.name = @"Dec";
    _decFixSpot = (LLFixTarget *)[IDKTask.stimController newVisualStimulus:targStimDesc];
    [_decFixSpot bindValuesToKeysWithPrefix:@"IDK"];
    return self;
}

- (void)makeDotsFunctionForSide:(long)dotSide;
{
    if (!IDKTask.trial.cohNoise) {
        // If there's no coherenc noise and this isn't the change side, there is no dynamic dot function
        noiseCohPC[dotSide] = [NSMutableData dataWithLength:sizeof(long)];
        noiseTimesMS[dotSide] = [NSMutableData dataWithLength:sizeof(long)];
        if (dotSide != IDKTask.trial.changeSide) {
            self.dots[dotSide].dotsFunction = nil;
        }
        // No noise on the change side just needs a single step of the coherence (and speed)
        else {
            float speedFactor = ((IDKTask.trial.changeIndex == kDecChange) ?
                                 [IDKTask.defaults floatForKey:kIDKDecSpeedCueKey] :
                                 1.0 / [IDKTask.defaults floatForKey:kIDKIncSpeedCueKey]);
            float changeSpeedDPS = self.dots[dotSide].speedDPS * speedFactor;
            self.dots[dotSide].dotsFunction = [NSArray arrayWithObject:
                                [LLDotFuncStep stepWithTimeMS:IDKTask.trial.preStepMS
                                coherence:IDKTask.trial.stepCohPC / 100.0 speedDPS:changeSpeedDPS alpha:1.0]];
        }
        self.noiseSign = 0;         // no noise on the change stimulus
        return;
    }
   // If there is coherence noise, create the noise function
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long preStepMS = IDKTask.trial.preStepMS;
    float videoFrameMS = 1000.0 / IDKTask.stimController.frameRateHz;
    long noisePeriodVFrames = round([defaults floatForKey:kIDKCohNoiseFrameMSKey] / videoFrameMS);
    float noisePeriodMS = noisePeriodVFrames * videoFrameMS;
    long noisePhaseMS = (rand() % noisePeriodVFrames) * videoFrameMS;
    float cohNoiseAmpPC = [defaults floatForKey:kIDKCohNoisePCKey];
    float speedDPS = self.dots[dotSide].speedDPS;
    BOOL needsChange = dotSide == IDKTask.trial.changeSide;
    long dotsBaseCohPC = IDKTask.trial.baseCohPC;
    long dotsRandCohPC = (1 - (rand() % 2) * 2) * cohNoiseAmpPC;
    NSMutableArray *dotsFuncArray = [NSMutableArray array];
    noiseCohPC[dotSide] = [NSMutableData dataWithBytes:&dotsRandCohPC length:sizeof(long)];
    noiseTimesMS[dotSide] = [NSMutableData dataWithLength:sizeof(long)];
    [dotsFuncArray addObject:[LLDotFuncStep stepWithTimeMS:0 coherence:(dotsBaseCohPC + dotsRandCohPC) / 100.0
                            speedDPS:speedDPS alpha:1.0]];
    long numFrames = (preStepMS + IDKTask.trial.stepMS) / noisePeriodMS;
    BOOL noiseSignSet = NO;
    for (long noiseFrame = 0; noiseFrame < numFrames; noiseFrame++) {
        long frameTimeMS = noiseFrame * noisePeriodMS + noisePhaseMS;
        // It's possible that the phase will be randomly selected to be 0 ms. If that is the case, we don't need
        // to do anything, because we always preload with a time of 0 ms. Just proceed with the next noise frame.
        if (frameTimeMS == 0) {
            continue;
        }
        // If we have reached the step, insert that change
        if (needsChange && frameTimeMS >= preStepMS) {
            dotsBaseCohPC = IDKTask.trial.stepCohPC;
            speedDPS *= ((IDKTask.trial.changeIndex == kDecChange) ? [IDKTask.defaults floatForKey:kIDKDecSpeedCueKey] :
                         1.0 / [IDKTask.defaults floatForKey:kIDKIncSpeedCueKey]);
            // If the noise frame isn't on the same video frame, post the step change as an extra change. Otherwise,
            // the change in dotsBaseCoh will appear with the noise frame change further down
            if (frameTimeMS - preStepMS >= videoFrameMS) {
                [noiseCohPC[dotSide] appendBytes:&dotsRandCohPC length:sizeof(long)];
                [noiseTimesMS[dotSide] appendBytes:&preStepMS length:sizeof(long)];
                [dotsFuncArray addObject:[LLDotFuncStep stepWithTimeMS:preStepMS
                        coherence:(dotsBaseCohPC + dotsRandCohPC) / 100.0 speedDPS:speedDPS alpha:1.0]];
            }
            needsChange = NO;
        }
        dotsRandCohPC = (1 - (rand() % 2) * 2) * cohNoiseAmpPC;
        [noiseCohPC[dotSide] appendBytes:&dotsRandCohPC length:sizeof(long)];
        [noiseTimesMS[dotSide] appendBytes:&frameTimeMS length:sizeof(long)];
        [dotsFuncArray addObject:[LLDotFuncStep stepWithTimeMS:frameTimeMS
                        coherence:(dotsBaseCohPC + dotsRandCohPC) / 100.0 speedDPS:speedDPS  alpha:1.0]];
        if (!noiseSignSet && dotSide == IDKTask.trial.changeSide && frameTimeMS > preStepMS + 100) {
            self.noiseSign = (dotsRandCohPC < 0) ? -1 : 1;
            noiseSignSet = YES;
        }
    }
    self.dots[dotSide].dotsFunction = dotsFuncArray;
}

-(void)makeStimuli;
{
    currentAziDeg = ((LLRDK *)_dots[kRFDots]).azimuthDeg;
    currentEleDeg = ((LLRDK *)_dots[kRFDots]).elevationDeg;
    long movieDurMS = IDKTask.trial.preStepMS + IDKTask.trial.stepMS;
    float dotAlpha = [IDKTask.defaults floatForKey:kIDKWrongDotsAlphaKey];
    long targetOnFrame = floor((movieDurMS + IDKTask.trial.targetDelayMS) / 1000.0 * IDKTask.stimController.frameRateHz);
    for (long d = kRFDots; d < kNumSides; d++) {
        LLRDK *theDots = _dots[d];
        theDots.onFrame = 0;
        theDots.offFrame = floor(movieDurMS / 1000.0 * IDKTask.stimController.frameRateHz);
        [theDots directSetDirectionDeg:[IDKTask.defaults floatForKey:kIDKPrefDirDegKey]];
        theDots.coherence = IDKTask.trial.baseCohPC / 100.0;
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
        if (d != IDKTask.trial.changeSide) {
            [theDots directSetForeColor:[theDots.foreColor colorWithAlphaComponent:dotAlpha]];
            float targetAlpha = [IDKTask.defaults floatForKey:kIDKWrongTargetAlphaKey];
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:targetAlpha]];
            theDots.dotsFunction = nil;
        }
        else {
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:1.0]];
        }
        // Make the dots function
        [self makeDotsFunctionForSide:d];
        [theDots makeMovie:movieDurMS];
    }
}

- (NSData *)noiseCohsForSide:(DotsSide)side;
{
    return noiseCohPC[side];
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

// Adjust the scaling of dot parameters if the eccentricity has changed
- (BOOL)scaleDots;
{
    float newAziDeg = [IDKTask.defaults floatForKey:kIDKDotsAziDegKey];
    float newEleDeg = [IDKTask.defaults floatForKey:kIDKDotsEleDegKey];
    BOOL change = (newAziDeg != currentAziDeg || newEleDeg != currentEleDeg);
    if (change) {
        if ([IDKTask.defaults boolForKey:kIDKScaleDotsKey]) {
            float currentEccDeg = sqrt(currentAziDeg * currentAziDeg + currentEleDeg * currentEleDeg);
            float newEccDeg = sqrt(newAziDeg * newAziDeg + newEleDeg * newEleDeg);
            float eccRatio = newEccDeg / currentEccDeg;
            // Both the RF and Opp dots are bounds to the same user defaults. We set the defaults to change both.
            LLRDKUniform *dots = _dots[kRFDots];
            [IDKTask.defaults setFloat:dots.radiusDeg * eccRatio forKey:kIDKDotsRadiusDegKey];
            [IDKTask.defaults setFloat:dots.dotDiameterDeg * eccRatio forKey:kIDKDotsDiameterDegKey];
            [IDKTask.defaults setFloat:dots.density / (eccRatio * eccRatio) forKey:kIDKDotsDensityKey];
        }
        currentAziDeg = newAziDeg;
        currentEleDeg = newEleDeg;
    }
    return change;
}

- (void)startStimuli;
{
    if (!stimActive) {
        abortStimuli = self.targetsOn = self.targetView = NO;
        stimActive = YES;
        stimFrame = IDKTask.behaveMonitor.diodeDelayMS = 0;
        NSString *deviceName = [IDKTask.dataController nameOfDeviceForDataOfType:@"photodiode"];
        photodiode = !([deviceName isEqualToString:@"None"] || [deviceName isEqualToString:@"Synthetic"]);
        [IDKTask.stimController atomicEnable:stimArray photodiodeFrame:0];
    }
}

- (void)stopAllStimuli;
{
    [IDKTask.stimController disable:[NSArray arrayWithObjects:self.decFixSpot, self.incFixSpot, nil]];
    IDKTask.behaveMonitor.fixWindow.fillMode = kFillNever;
    IDKTask.respWindows[kRFDots].fillMode = IDKTask.respWindows[kOppDots].fillMode = kFillNever;

    if (stimActive) {
        abortStimuli = YES;
        while (stimActive) {};
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = IDKTask.stimController.viewportSize.x;
    theSize.height = IDKTask.stimController.viewportSize.y;
    return theSize;
}

@end
