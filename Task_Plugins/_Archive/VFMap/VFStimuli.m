/*
VFStimuli.m
Stimulus generation for VFMap
March 29, 2003 JHRM
*/

#import "VF.h"
#import "VFMap.h"
#import "VFStimuli.h"
#import "VFUtilities.h"

#define kStimulusMonitorID @"VFMap Stimulus"

@implementation VFStimuli

- (void)clearStimList
{
    [mapStimList removeAllObjects];
}

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    StimDesc *pSD;
    long stimState, stimIndex;

    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        self.stimSequenceUnderway = YES;
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        if (stimuli[index] == self.mappingGabor) {
            pSD = &currentStimDescs;
            stimState = ((NSNumber *)states[index]).longValue;
            stimIndex = currentStimIndex;
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOn" withData:&stimIndex];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulus" withData:pSD];
                [task.digitalOut outputEventName:@"stimulusOn" withData:(float)currentStimIndex];
                if (doDigitalCodes) {
                    [task.digitalOut outputEventName:@"contrast" withData:pSD->contrastPC / 100.0];
                    [task.digitalOut outputEventName:@"temporalFreq" withData:pSD->temporalFreqHz];
                    [task.digitalOut outputEventName:@"azimuth" withData:pSD->azimuthDeg];
                    [task.digitalOut outputEventName:@"elevation" withData:pSD->elevationDeg];
                    [task.digitalOut outputEventName:@"orientation" withData:pSD->directionDeg];
                    [task.digitalOut outputEventName:@"spatialFreq" withData:pSD->spatialFreqCPD];
                    [task.digitalOut outputEventName:@"radius" withData:pSD->radiusDeg];
                    [task.digitalOut outputEventName:@"sigma" withData:pSD->sigmaDeg];
                }
            }
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&currentStimIndex];
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.digitalOut outputEventName:@"stimulusOff" withData:(float)currentStimIndex];
                if (++currentStimIndex < [mapStimList count]) {
                    [self loadGabor];
                    [task.stimController atomicEnable:[NSArray arrayWithObject:self.mappingGabor]];
                }
            }
        }
    }

    if (currentStimIndex < [mapStimList count]) {
        if (self.abortStimuli) {
            [task.stimController disable:[NSArray arrayWithObject:self.self.mappingGabor]];
            self.stimSequenceUnderway = self.stimulusOn = NO;
        }
    }
    else {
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
    mapStimList = [[NSMutableArray alloc] init];
    _stimulusOn = NO;
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _mappingGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_mappingGabor removeKeysFromBinding:@[kLLDirectionDegKey, kLLTemporalPhaseDegKey, kLLContrastKey,
                                       kLLSpatialPhaseDegKey, kLLTemporalFreqHzKey]];
    _mappingGabor.achromatic = YES;
    [_mappingGabor bindValuesToKeysWithPrefix:@"VF"];
    return self;
}

- (void)loadGabor;
{
    StimDesc desc, *pSD;

    LLGabor *gabor = self.mappingGabor;
    [mapStimList[currentStimIndex] getValue:&desc];
    currentStimDescs = desc;
    pSD = &desc;
    if (pSD->spatialFreqCPD == 0) {                    // Change made by Incheol and Kaushik to get gaussians
        [gabor directSetSpatialPhaseDeg:90.0];
    }
    [gabor directSetSigmaDeg:pSD->sigmaDeg];
    [gabor directSetRadiusDeg:pSD->radiusDeg];
    [gabor directSetAzimuthDeg:pSD->azimuthDeg elevationDeg:pSD->elevationDeg];
    [gabor directSetSpatialFreqCPD:pSD->spatialFreqCPD];
    [gabor directSetDirectionDeg:pSD->directionDeg];
    [gabor directSetContrast:pSD->contrastPC / 100.0];
    [gabor directSetTemporalFreqHz:pSD->temporalFreqHz];
    gabor.temporalModulation = pSD->temporalModulation;
    gabor.onFrame = pSD->stimOnFrame;
    gabor.offFrame = pSD->stimOffFrame;
}

- (void)makeStimList;
{
    long stimDurMS = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMapStimDurationMSKey];
    long stimFrames = ceil(stimDurMS / 1000.0 * task.stimController.frameRateHz);
    
    [task.mapStimTable makeMapStimList:mapStimList lastFrame:stimFrames];
}

- (void)releaseStimuli;
{
    [self.mappingGabor unbindValues];
    self.mappingGabor = nil;
}

- (void)startStimSequence;
{
    if (!self.stimulusOn) {
        doDigitalCodes = [[NSUserDefaults standardUserDefaults] boolForKey:kVFDoDigitalKey];
        currentStimIndex = 0;
        [self loadGabor];
        self.firstFrame = -1;
        self.stimFrame = 0;
        self.stimulusOn = YES;
        self.abortStimuli = NO;
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.mappingGabor]];
    }
}

// Stop displaying all stimuli, including fix spot

- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

- (void)tallyStimList:(long)count
{
    [task.mapStimTable tallyStimList:mapStimList count:count];
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
