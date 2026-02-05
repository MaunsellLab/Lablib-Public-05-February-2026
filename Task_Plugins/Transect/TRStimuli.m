/*
TRStimuli.m
Stimulus generation for Transect
March 29, 2003 JHRM
*/

#import "TR.h"
#import "TRStimuli.h"
#import "TRUtilities.h"

@interface TRStimuli()

@property StimDesc stimDesc;

@end

@implementation TRStimuli {

    BOOL            doneList[kMaxStimuli][kMaxStimuli][kMaxStimuli][kMaxStimuli];
    float           maxValues[kMapTypes];
    float           minValues[kMapTypes];
    float           numStim[kMapTypes];
    TrialDesc       trial;
}

long startFrame;                        // count for first frame in stimulus of trial
NSString *stimulusMonitorID = @"Transect Stimulus";

- (void)clearDoneTable;
{
    trBlockStatus.stimDoneThisBlock = 0;
    for (long a = 0; a < numStim[kAzimuth]; a++) {
        for (long e = 0; e < numStim[kElevation]; e++) {
            for (long c = 0; c < numStim[kContrast]; c++) {
                for (long p = 0; p < numStim[kPower]; p++) {
                    doneList[a][e][c][p] = 0;
                }
            }
        }
    }
}

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                         // must force unbinding to complete before Transect unloads settings
}

- (void)doGaborSettings;
{
    [self.gabor runSettingsDialog];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        startFrame = frame;
        self.stimSequenceUnderway = YES;
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                [task.behaveMonitor markTargetOn];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                long stimIndex = 0;
                [task.dataDoc putEvent:@"stimulusOn" withData:&stimIndex];
                [task.digitalOut outputEventName:@"stimulusOn" withData:frame - startFrame];
                [task.digitalOut outputEventName:@"preStimDurMS" withData:trial.preStimMS];
                [task.digitalOut outputEventName:@"visualStimPC" withData:trial.contrastPC];
                [task.digitalOut outputEventName:@"visualDurMS" withData:trial.visualDurMS];
                [task.digitalOut outputEventName:@"optoDelay" withData:trial.optiDelayMS];
                [task.digitalOut outputEventName:@"rampDurMS" withData:trial.optiRampMS];
                if (trial.optiPowerMW > 30.0) {
                    [task.digitalOut outputEventName:@"powerStimMW" withData:trial.optiPowerMW];
                }
                else {
                    [task.digitalOut outputEventName:@"powerStimUW" withData:trial.optiPowerMW * 1000.0];
                }
                [task.digitalOut outputEventName:@"powerDurMS" withData:trial.optiDurMS];
                [task.digitalOut outputEventName:@"quenchDelayMS" withData:trial.quenchDelayMS];
                [task.digitalOut outputEventName:@"quenchPowerMW" withData:trial.quenchPowerMW];
                [task.digitalOut outputEventName:@"quenchDurMS" withData:trial.quenchDurMS];
                [task.digitalOut outputEventName:@"temporalFreq" withData:self.gabor.temporalFreqHz];
                [task.digitalOut outputEventName:@"spatialFreq" withData:self.gabor.spatialFreqCPD];
                [task.digitalOut outputEventName:@"radius" withData:self.gabor.radiusDeg];
                [task.digitalOut outputEventName:@"sigma" withData:self.gabor.sigmaDeg];
                [task.digitalOut outputEventName:@"azimuth" withData:self.gabor.azimuthDeg];
                [task.digitalOut outputEventName:@"elevation" withData:self.gabor.elevationDeg];
                [task.digitalOut outputEventName:@"orientation" withData:self.gabor.directionDeg];
            }
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                long stimIndex = 0;
                [task.dataDoc putEvent:@"stimulusOff" withData:&stimIndex];
                [task.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                self.stimulusOn = NO;
            }
        }
    }
    if (self.abortStimuli && self.stimulusOn) {
        self.gabor.enabled = self.stimulusOn = NO;
    }
    else {
        self.stimFrame = self.stimFrame + 1;
    }
}

- (instancetype)init;
{
    float frameRateHz = task.stimController.frameRateHz;
    
    if (!(self = [super init])) {
        return nil;
    }
    self.monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / frameRateHz];
    
// Create and initialize the visual stimuli

    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [self.gabor bindValuesToKeysWithPrefix:@"TR"];

// Register for notifications about changes to the gabor settings

    return self;
}

// Load blockStatus with the individual stimulus values
- (void)loadBlockStatusValues;
{
    long *typeNums[] = {&trBlockStatus.numAzimuths, &trBlockStatus.numElevations, &trBlockStatus.numContrasts,
                                                                                        &trBlockStatus.numPowers, nil};
    float *typeValues[] = {trBlockStatus.azimuthsDeg, trBlockStatus.elevationsDeg, trBlockStatus.contrastsPC,
                                                                                        trBlockStatus.powersMW, nil};
    for (long type = 0; type < kMapTypes; type++) {
        *typeNums[type] = numStim[type];
        for (long index = 0; index < numStim[type]; index++) {
            typeValues[type][index] = minValues[type];
            if (numStim[type] > 1) {
                typeValues[type][index] += index * (maxValues[type] - minValues[type]) / (numStim[type] - 1);
            }
        }
    }
    trBlockStatus.blocksDone = 0;
    [self clearDoneTable];
    [task.dataDoc putEvent:@"blockStatus" withData:&trBlockStatus];
}

// select the stimulus to do. Draw so odds are in proportion to the number of each stim needed
- (StimDesc)randomStimulus;
{
    long aIndex, eIndex, cIndex, pIndex;
    
    long stimIndex = rand() % (trBlockStatus.stimPerBlock - trBlockStatus.stimDoneThisBlock);
    long indexInc = numStim[kElevation] * numStim[kContrast] * numStim[kPower];
    for (aIndex = 0; stimIndex - aIndex * indexInc >= indexInc; aIndex++);
    stimIndex -= aIndex * indexInc;
    indexInc /= numStim[kElevation];
    for (eIndex = 0; stimIndex - eIndex * indexInc >= indexInc; eIndex++);
    stimIndex -= eIndex * indexInc;
    indexInc /= numStim[kContrast];
    for (cIndex = 0; stimIndex - cIndex * indexInc >= indexInc; cIndex++);
    stimIndex -= cIndex * indexInc;
    indexInc /= numStim[kPower];
    for (pIndex = 0; stimIndex - pIndex * indexInc >= indexInc; pIndex++);
    // Now that we found a random starting position we can search incrementally for a stimulus that needs doing
    long aStartIndex = aIndex;
    long eStartIndex = eIndex;
    long cStartIndex = cIndex;
    long pStartIndex = pIndex;
    while (doneList[aIndex][eIndex][cIndex][pIndex]) {
        pIndex = (pIndex + 1) % (long)roundf(numStim[kPower]);
        if (pIndex == pStartIndex) {
            cIndex = (cIndex + 1) % (long)roundf(numStim[kContrast]);
            if (cIndex == cStartIndex) {
                eIndex = (eIndex + 1) % (long)roundf(numStim[kElevation]);
                if (eIndex == eStartIndex) {
                    aIndex = (aIndex + 1) % (long)roundf(numStim[kAzimuth]);
                    if (aIndex == aStartIndex) {
                        NSAssert(NO, @"TRStimuli:randomStimulus: failed to find untested value");
                    }
                }
            }
        }
    }
    _stimDesc.azimuthIndex = aIndex;
    _stimDesc.azimuthDeg = trBlockStatus.azimuthsDeg[aIndex];
    _stimDesc.elevationIndex = eIndex;
    _stimDesc.elevationDeg = trBlockStatus.elevationsDeg [eIndex];
    _stimDesc.contrastIndex = cIndex;
    _stimDesc.contrastPC = trBlockStatus.contrastsPC[cIndex];
    _stimDesc.powerIndex = pIndex;
    _stimDesc.powerMW = trBlockStatus.powersMW[pIndex];
    _stimDesc.frameRateHz = task.stimController.frameRateHz;
    _stimDesc.stimOnFrame = 0;
    _stimDesc.stimOffFrame = [task.defaults integerForKey:kTRVisualDurMSKey] / 1000.0
                            * task.stimController.frameRateHz;
    _stimDesc.topUpStimulus = (rand() % 100) < [task.defaults floatForKey:kTRTopUpFractionKey] * 100.0;
    if (_stimDesc.topUpStimulus) {
        _stimDesc.contrastPC = [task.defaults floatForKey:kTRTopUpContrastPCKey];
        _stimDesc.powerMW = 0.0;
    }
    return _stimDesc;
}

// Open the shutter if we have access to a shutter enabled device
- (void)shutterOpen;
{
    LLDataDevice *DODevice = [task.dataController deviceWithName:@"NIDAQ"];
    if (DODevice == nil) {
        NSLog(@"TRStimuli:shutterOpen -- no NIDAQ device for shutter control");
    }
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {
        return;
    }
    trial = *pTrial;
    self.stimFrame = 0;
    [self.gabor store];
    [self.gabor directSetContrast:self.stimDesc.contrastPC / 100.0];
    [self.gabor directSetAzimuthDeg:self.stimDesc.azimuthDeg elevationDeg:self.stimDesc.elevationDeg];
    self.gabor.onFrame = self.stimDesc.stimOnFrame;
    self.gabor.offFrame = self.stimDesc.stimOffFrame;
    self.stimulusOn = YES;
    self.abortStimuli = self.stimSequenceUnderway = NO;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.gabor] photodiodeFrame:0];
    if ([task.dataController startScanOfType:kAnalogOutputType]) { // won't start if photodiode is enabled
        [task.behaveMonitor markTargetOn];
    }
}

- (StimDesc *)stimDescData;
{
    return &_stimDesc;
}

// Stop on-going stimulation and clear the display
- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
       while (self.stimulusOn) {};
        [self.gabor restore];
    }
    // Close the shutter if we have access to a shutter enabled device
    LLDataDevice *DODevice = [task.dataController deviceWithName:@"NIDAQ"];
    if (DODevice == nil) {
        NSLog(@"TRStimuli:StopAllStimuli -- no NIDAQ device for shutter control");
    }
}

- (void)tallyStimulus;
{
    if (!self.stimDesc.topUpStimulus) {
        doneList[_stimDesc.azimuthIndex][_stimDesc.elevationIndex][_stimDesc.contrastIndex][_stimDesc.powerIndex] = YES;
    }
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindGabor;
{
    if (self.gabor != nil) {
        [self.gabor unbindValues];
        self.gabor = nil;                                   // setting to nil releases the current gabor
    }
}
// Check for any changes in the stimulus numbers or ranges; count the number of trials done in this block
- (void)updateBlockStatus;
{
    NSString *tags[] = {@"azimuthDeg", @"elevationDeg", @"contrastPC", @"powerMW", nil};
    BOOL valueChanged = NO;
    NSArray *cArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kTRStimCountsArrayKey];
    NSArray *vArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kTRStimValuesArrayKey];
    trBlockStatus.stimPerBlock = 1;
    for (long index = 0; index < kMapTypes; index++) {
        valueChanged |= [TRUtilities floatValueChanged:[cArray[0][tags[index]] floatValue] oldValue:&numStim[index]];
        valueChanged |= [TRUtilities floatValueChanged:[vArray[0][tags[index]] floatValue] oldValue:&minValues[index]];
        valueChanged |= [TRUtilities floatValueChanged:[vArray[1][tags[index]] floatValue] oldValue:&maxValues[index]];
        trBlockStatus.stimPerBlock *= numStim[index];
    }
    trBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kTRBlockLimitKey];
    if (valueChanged) {
        [self loadBlockStatusValues];                   // reset the block status values
    }
    else {
        trBlockStatus.stimDoneThisBlock = 0;
        for (long a = 0; a < numStim[kAzimuth]; a++) {
            for (long e = 0; e < numStim[kElevation]; e++) {
                for (long c = 0; c < numStim[kContrast]; c++) {
                    for (long p = 0; p < numStim[kPower]; p++) {
                        trBlockStatus.stimDoneThisBlock += doneList[a][e][c][p];
                    }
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
