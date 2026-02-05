/*
IDMStimuli.m
Stimulus generation for IDPhys3
March 29, 2003 JHRM
*/

#import "IDM.h"
#import "IDPhys3.h"
#import "IDMStimuli.h"
#import "IDMUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLRDKUniform.h>

#define kStimulusMonitorID      @"IDPhys3 Stimulus"

@interface IDMStimuli()

@property (readonly, strong) LLFixTarget *decFixSpot;
@property (readonly, strong) LLFixTarget *incFixSpot;

@end

@implementation IDMStimuli
{
    BOOL abortStimuli;
    float currentAziDeg;
    float currentEleDeg;
    RDKData *dotsData[kNumSides];
    long dotSeeds[kNumChangeTypes][kMaxCohStep];
    BOOL photodiode;
    BOOL stimActive;
    NSArray *stimArray;
    long stimFrame;
}

- (void) dealloc;
{
    [IDMTask.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)doFixSpotSettings:(ChangeType)changeType;
{
    LLFixTarget *fixSpot = (changeType == kDecChange) ? self.decFixSpot : self.incFixSpot;
    [fixSpot runSettingsDialog];
}

// Display the target for while after the animal has made its choice
- (void)displayTarget;
{
    long targetOnMS = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMTargetViewMSKey];
    
    if (targetOnMS <= 0 || stimActive || self.targetView) {
        return;
    }
    LLFixTarget *theTarget = _targetSpots[IDMTask.trial.changeSide];
    theTarget.onFrame = 0;
    theTarget.offFrame = targetOnMS / 1000.0 * IDMTask.stimController.frameRateHz;
    [IDMTask.stimController atomicEnable:[NSArray arrayWithObject:theTarget] photodiodeFrame:0];
    self.targetView = YES;
}

- (RDKData *)dotsData:(DotsSide)dotsSide;
{
    return dotsData[dotsSide];
}

- (void)fixSpotAlpha:(float)alpha;
{
    LLFixTarget *fixSpot = (IDMTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
}

- (void)fixSpotOn:(float)alpha;
{
    IDMTask.behaveMonitor.diodeDelayMS = 0;
    LLFixTarget *fixSpot = (IDMTask.trial.changeIndex == kDecChange) ? self.decFixSpot : self.incFixSpot;
    fixSpot.foreColor = [fixSpot.foreColor colorWithAlphaComponent:alpha];
    fixSpot.onFrame = 0;
    fixSpot.offFrame = -1;
    IDMTask.behaveMonitor.fixWindow.fillMode = kFillAlways;
    [IDMTask.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    // First check whether we are in the optional target display at the end of a trial
    if (self.targetView) {
        for (long index = 0; index < states.count; index++) {
            if (stimuli[index] == _targetSpots[IDMTask.trial.changeSide]) {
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
        [IDMTask.stimController disable:stimArray];
        stimActive = abortStimuli = self.targetsOn = self.targetView = NO;
        return;
    }
    if (stimFrame == 0) {
        [_monitor reset];
        if (!photodiode) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - _trialStartTimeS) * 1000;
            [IDMTask.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else if (![_monitor recordEvent]) {
        [IDMTask.stimController signpostEventWithName:@"Late Frame" message:@""];
    }
    [IDMTask.stimController signpostEventWithName:@"Late Frame" message:@""];
    for (long index = 0; index < states.count; index++) {
        long stimState = ((NSNumber *)states[index]).longValue;
        if (stimuli[index] == _dots[kRFDots]) {
            if (stimState & kStimOn) {
                [IDMTask.behaveMonitor markPrestimStart];
                [IDMTask.dataDoc putEvent:@"dotsOn" withData:&stimFrame];
                [IDMTask.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                [IDMTask.digitalOut outputEventName:@"stimulusOn" withData:stimFrame];
            }
            if (stimState & kStimOff) {
                [IDMTask.dataDoc putEvent:@"stimulusOff" withData:&stimFrame];
                [IDMTask.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                [IDMTask.digitalOut outputEventName:@"stimulusOff" withData:stimFrame];
            }
        }
        if (stimState & kStimChangeStart) {                     // coherence step (from dots only)
            [IDMTask.dataDoc putEvent:@"dotCohStepFrame" withData:&stimFrame];
        }
        if (stimuli[index] == _targetSpots[kRFDots] && stimState & kStimOn) {
            [IDMTask.behaveMonitor markTargetOn];
            IDMTask.respWindows[kRFDots].fillMode = IDMTask.respWindows[kOppDots].fillMode = kFillAlways;
            long changeSide = IDMTask.trial.changeSide;
            [IDMTask.dataDoc putEvent:@"targetsOn" withData:&changeSide];
            [IDMTask.digitalOut outputEventName:@"targetOn" withData:changeSide];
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
    [IDMTask.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / IDMTask.stimController.frameRateHz];
    stimActive = NO;

    // Create and initialize the visual stimuli
    VisualStimDesc dotsStimDesc = {.name = @"RFDots", .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    VisualStimDesc targStimDesc = {.name = @"0Target", .type = kFixTarget, .owner = (id<LLVisualStimOwner>)self,
                                                                        .renderLayer = 1};
    NSMutableArray *dotArray = [[NSMutableArray alloc] init];
    NSMutableArray *targArray = [[NSMutableArray alloc] init];
    for (DotsSide d = kRFDots; d < kNumSides; d++) {
        dotsStimDesc.type = kRDKUniform;
        LLRDK *cohDots = (LLRDKUniform *)[IDMTask.stimController newVisualStimulus:dotsStimDesc];
        [cohDots bindValuesToKeysWithPrefix:@"IDM"];
        [cohDots unbind:kLLCoherenceKey];               // don't allow conflicts with coherence
        [cohDots unbind:kLLDirectionDegKey];            // don't allow conflicts with dialog pref dir setting
        [cohDots unbind:kLLRandomSeedKey];              // don't allow conflicts with dialog random seed

        LLFixTarget *target = (LLFixTarget *)[IDMTask.stimController newVisualStimulus:targStimDesc];
        [target bindValuesToKeysWithPrefix:@"IDM"];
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
    [self newFrozenDots];
    _targetSpots = [NSArray arrayWithArray:targArray];
    stimArray = [NSArray arrayWithObjects:_dots[kRFDots], _dots[kOppDots], _targetSpots[kRFDots],
                                                                    _targetSpots[kOppDots], nil];
    currentAziDeg = ((LLRDK *)_dots[kRFDots]).azimuthDeg;
    currentEleDeg = ((LLRDK *)_dots[kRFDots]).elevationDeg;

    // Create the fix and target spots
    targStimDesc.name = @"Inc";
    _incFixSpot = (LLFixTarget *)[IDMTask.stimController newVisualStimulus:targStimDesc];
    [_incFixSpot bindValuesToKeysWithPrefix:@"IDM"];
    targStimDesc.name = @"Dec";
    _decFixSpot = (LLFixTarget *)[IDMTask.stimController newVisualStimulus:targStimDesc];
    [_decFixSpot bindValuesToKeysWithPrefix:@"IDM"];
    return self;
}

-(void)makeStimuli:(TrialDesc)trial;
{
    currentAziDeg = ((LLRDK *)_dots[kRFDots]).azimuthDeg;
    currentEleDeg = ((LLRDK *)_dots[kRFDots]).elevationDeg;
    long movieDurMS = IDMTask.trial.preStepMS + IDMTask.trial.stepMS;
    float speedFactor = ((trial.changeIndex == kDecChange) ? [IDMTask.defaults floatForKey:kIDMDecSpeedCueKey] :
                         1.0 / [IDMTask.defaults floatForKey:kIDMIncSpeedCueKey]);
    float dotAlpha = [IDMTask.defaults floatForKey:kIDMWrongDotsAlphaKey];
    long targetOnFrame = floor((movieDurMS + trial.targetDelayMS) / 1000.0 * IDMTask.stimController.frameRateHz);
    BOOL frozenDots = [IDMTask.defaults boolForKey:kIDMFrozenDotsKey];
    for (long d = kRFDots; d < kNumSides; d++) {
        LLRDK *theDots = _dots[d];
        LLFixTarget *theTargetSpot = _targetSpots[d];
        theDots.onFrame = 0;
        theDots.offFrame = floor(movieDurMS / 1000.0 * IDMTask.stimController.frameRateHz);
        [theDots directSetDirectionDeg:trial.driftDirDeg];
        theDots.coherence = IDMTask.trial.baseValue / 100.0;
        theTargetSpot.onFrame = targetOnFrame;
        theTargetSpot.offFrame = -1;
        if (d == kRFDots) {
            [theTargetSpot directSetAzimuthDeg:currentAziDeg elevationDeg:currentEleDeg];
        }
        else {
            [theDots directSetAzimuthDeg:-currentAziDeg elevationDeg:-currentEleDeg];
            [theTargetSpot directSetAzimuthDeg:-currentAziDeg elevationDeg:-currentEleDeg];
        }
        if (d == IDMTask.trial.changeSide) {
            float changeSpeedDPS = theDots.speedDPS * speedFactor;
            [theDots directSetForeColor:[theDots.foreColor colorWithAlphaComponent:dotAlpha]];
            theDots.dotsFunction = [NSArray arrayWithObject:[LLDotFuncStep stepWithTimeMS:IDMTask.trial.preStepMS
                            coherence:IDMTask.trial.stepValue / 100.0 speedDPS:changeSpeedDPS alpha:1.0]];
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:1.0]];
        }
        else {
            theDots.dotsFunction = nil;
            [theDots directSetForeColor:[theDots.foreColor colorWithAlphaComponent:dotAlpha]];
            float targetAlpha = [IDMTask.defaults floatForKey:kIDMWrongTargetAlphaKey];
            [theTargetSpot directSetForeColor:[theTargetSpot.foreColor colorWithAlphaComponent:targetAlpha]];
        }
        // if dot noise is frozen, use the same seed on both sides. We have to cache the dotsData after the
        // seed is set but before makeMovie is called, because makeMovie automatically advances the seed.
        if (frozenDots) {
            [theDots directSetRandomSeed:dotSeeds[IDMTask.trial.changeIndex][IDMTask.trial.stepIndex]];
            dotsData[d] = [theDots dotsData];
        }
        [theDots makeMovie:movieDurMS];
    }
}

// Make new seeds for the random dot movies
- (void)newFrozenDots;
{
    for (ChangeType change = kDecChange; change < kNumChangeTypes; change++) {
        for (long step = 0; step < kMaxCohStep; step++) {
            dotSeeds[change][step] = LLRandom();
        }
    }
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
    float newAziDeg = [IDMTask.defaults floatForKey:kIDMDotsAziDegKey];
    float newEleDeg = [IDMTask.defaults floatForKey:kIDMDotsEleDegKey];
    BOOL change = (newAziDeg != currentAziDeg || newEleDeg != currentEleDeg);
    if (change) {
        if ([IDMTask.defaults boolForKey:kIDMScaleDotsKey]) {
            float currentEccDeg = sqrt(currentAziDeg * currentAziDeg + currentEleDeg * currentEleDeg);
            float newEccDeg = sqrt(newAziDeg * newAziDeg + newEleDeg * newEleDeg);
            float eccRatio = newEccDeg / currentEccDeg;
            // Both the RF and Opp dots are bounds to the same user defaults. We set the defaults to change both.
            LLRDKUniform *dots = _dots[kRFDots];
            [IDMTask.defaults setFloat:dots.radiusDeg * eccRatio forKey:kIDMDotsRadiusDegKey];
            [IDMTask.defaults setFloat:dots.dotDiameterDeg * eccRatio forKey:kIDMDotsDiameterDegKey];
            [IDMTask.defaults setFloat:dots.density / (eccRatio * eccRatio) forKey:kIDMDotsDensityKey];
        }
        currentAziDeg = newAziDeg;
        currentEleDeg = newEleDeg;
    }
    return change;
}

- (void)startStimuli;
{
    if (!stimActive) {
        stimActive = YES;
        abortStimuli = self.targetsOn = self.targetView = NO;
        stimFrame = IDMTask.behaveMonitor.diodeDelayMS = 0;
        NSString *deviceName = [IDMTask.dataController nameOfDeviceForDataOfType:@"photodiode"];
        photodiode = !([deviceName isEqualToString:@"None"] || [deviceName isEqualToString:@"Synthetic"]);
        [IDMTask.stimController atomicEnable:stimArray photodiodeFrame:0];
    }
}

- (void)stopAllStimuli;
{
    [IDMTask.stimController disable:[NSArray arrayWithObjects:self.decFixSpot, self.incFixSpot, nil]];
    IDMTask.behaveMonitor.fixWindow.fillMode = kFillNever;
    IDMTask.respWindows[kRFDots].fillMode = IDMTask.respWindows[kOppDots].fillMode = kFillNever;

    if (stimActive) {
        abortStimuli = YES;
        while (stimActive) {};
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = IDMTask.stimController.viewportSize.x;
    theSize.height = IDMTask.stimController.viewportSize.y;
    return theSize;
}

@end
