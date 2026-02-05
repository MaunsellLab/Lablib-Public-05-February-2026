/*
IDPStimuli.m
Stimulus generation for IDPsych
March 29, 2003 JHRM
*/

#import "IDP.h"
#import "IDPsych.h"
#import "IDPStimuli.h"
#import "IDPUtilities.h"
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLDotFuncStep.h>

#define kStimulusMonitorID      @"IDPsych Stimulus"

@interface IDPStimuli()

@property BOOL abortStimuli;
@property long firstFrame;
@property long stimFrame;
@property (strong) NSMutableArray *stimList;
@property BOOL stimulusOn;
@property long targetOnFrame;

@end

@implementation IDPStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:kStimulusMonitorID];
}

- (void)fixSpotOn:(float)luminance;
{
    self.fixSpot.foreColor = [NSColor colorWithRed:luminance green:luminance blue:luminance alpha:1.0];
    self.fixSpot.onFrame = 0;
    self.fixSpot.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        if ([[task.dataController nameOfDeviceForDataOfType:@"photodiode"] isEqualToString:@"Synthetic"]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [task.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else  {
        [self.monitor recordEvent];
    }
    for (long index = 0; index < states.count; index++) {
        if (stimuli[index] == self.dots[task.trial.changeLoc]) {
            long stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimChangeStart) {
                self.targetOnFrame = self.stimFrame;
            }
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOff" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimulusOffFrame" withData:&_stimFrame];
                [task.digitalOut outputEventName:@"stimulusOff" withData:_stimFrame];
                [task.dataDoc putEvent:@"targetOn"];
                [task.behaveMonitor markTargetOn];
                [task.digitalOut outputEventName:@"targetOn" withData:_stimFrame];
                self.fixSpot.foreColor = [NSColor blackColor];
                self.stimulusOn = NO;
            }
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOn" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimulusOnFrame" withData:&_stimFrame];
                [task.digitalOut outputEventName:@"stimulusOn" withData:_stimFrame];
            }
        }
    }
    if (self.abortStimuli) {
        [task.stimController disable:self.dots];
        self.stimulusOn = NO;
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
    _dots = [[NSMutableArray alloc] init];
    VisualStimDesc stimDesc = {.type = kRandomDots, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    for (long d = 0; d < kNumLocations; d++) {
        LLRandomDots *theDots = (LLRandomDots *)[task.stimController newVisualStimulus:stimDesc];
        if (d == kDotsRight) {                           // right patch mirrors left patch position
            [theDots removeKeysFromBinding:@[kLLAzimuthDegKey, kLLElevationDegKey]];
        }
        [theDots bindValuesToKeysWithPrefix:@"IDP"];
        [_dots addObject:theDots];
    }
    stimDesc.type = kFixTarget;
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:stimDesc];
    [_fixSpot bindValuesToKeysWithPrefix:@"IDP"];
    return self;
}

-(void)makeStimuli;
{
    long onFrame = 0;
    long offFrame = (task.trial.baseDurMS + task.trial.stepDurMS) / 1000.0 * task.stimController.frameRateHz;
    float directionDeg;
    if ([task.defaults boolForKey:kIDPRandomDriftDirKey]) {
        directionDeg = rand() % 360;
    }
    else {
        directionDeg = [task.defaults floatForKey:kIDPDotsDirectionDegKey];
    }
    float baseCoherencePC = fabs([task.defaults floatForKey:kIDPBaseCohPCKey]);
    for (long d = 0; d < kNumLocations; d++) {
        LLRandomDots *theDots = self.dots[d];
        // Force the left dots to have a negative azimuth and right dots a positive azimuth and opposite elevation
        [theDots directSetAzimuthDeg:copysign([task.defaults floatForKey:@"IDPDotsAzimuthDeg"], d * 2 - 1)
                 elevationDeg:copysign([task.defaults floatForKey:@"IDPDotsElevationDeg"], (1 - d) * 2 - 1)];
        theDots.onFrame = onFrame;
        theDots.offFrame = offFrame;
        theDots.directionDeg = directionDeg;
        theDots.coherence = baseCoherencePC / 100.0;
        if (d == task.trial.changeLoc) {
            theDots.dotsFunction = [NSArray arrayWithObject:[[LLDotFuncStep alloc] initWithTimeMS:task.trial.baseDurMS
                                                                    coherence:task.trial.stepCohPC / 100.0]];
        }
        else {
            theDots.dotsFunction = nil;                // no coherence step for this stimulus
        }
        [theDots makeMovie:task.trial.baseDurMS + task.trial.stepDurMS + 200];
    }
}

- (void)releaseStimuli;
{
    [self.fixSpot unbindValues];
    [self.dots makeObjectsPerformSelector:NSSelectorFromString(@"unbindValues")];
    _fixSpot = nil;
    _dots = nil;
}

- (void)startStimuli;
{
    if (!self.stimulusOn) {
        self.stimFrame = 0;
        self.stimulusOn = YES;
        self.targetOnFrame = -1;
        self.abortStimuli = self.targetOn = NO;
        long offFrame = task.trial.baseDurMS / 1000.0 * task.stimController.frameRateHz;
        task.behaveMonitor.diodeDelayMS = offFrame / task.stimController.frameRateHz * 1000;
        [task.stimController atomicEnable:self.dots photodiodeFrame:0];
    }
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

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
