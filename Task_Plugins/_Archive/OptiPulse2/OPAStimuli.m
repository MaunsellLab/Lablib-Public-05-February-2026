/*
OPAStimuli.m
Stimulus generation for OptiPulse2
March 29, 2003 JHRM
*/

#import "OPA.h"
#import "OPAStimuli.h"

#define kMidGray                0.5
#define kAdjusted(color, power) (kMidGray + (color - kMidGray) / 100.0 * power)

NSString *stimulusMonitorID = @"OptiPulse2 Stimulus";

@implementation OPAStimuli

- (void)backgroundDim;
{
    float idleGray = [[NSUserDefaults standardUserDefaults] floatForKey:kOPAIdleGrayKey];
    task.stimController.view.clearColor = MTLClearColorMake(idleGray, idleGray, idleGray, 1.0);
}

- (void)backgroundNormal;
{
    task.stimController.view.clearColor = MTLClearColorMake(0.5, 0.5, 0.5, 1.0);
}

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];
}

// The NIDAQ hardware is triggered as soon as possible after the first frame of the stimulus sequence is drawn.
// If we have a photodiode, that will initiate a hardware trigger as soon as the frame is drawn.  If we are using
// a digital output trigger (!trial.syntheticDigitalOutput), we engages that immediately after frame 0 has been
// drawn.  Failing that, we do a programmatic trigger immediately after the first frame is drawn.
//
// For calibration purposes, we always put out the digital hardware trigger if we can, so it can be used to determine
// the latency between the drawing being completed here and the triggering of the NIDAQ (whether by the hardware
// line or the photodiode.

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
//        self.stimSequenceUnderway = YES;
//        if (!trial.syntheticDigitalOutput) {        // do hardware trigger (photodiode or no, for calibrations)
//            [task.dataController digitalOutputBitsOn:kLaserBit];
//            [task.dataController digitalOutputBitsOff:kLaserBit];
//        }
        [task.nidaq start:task.nidaqTask];                  // tell nidaq it's time to start
//        if (!self.photodiode) {                           // no photodiode hardware trigger...
//            if (trial.syntheticDigitalOutput) {           // no hardware trigger...
//                [task.nidaq start:task.nidaqTask];        // try a programmatic trigger
//            }
//        }
    }
//    else if (self.stimSequenceUnderway) {
    else {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                if (stimuli[index] == self.rampGabor) {
                    task.stimulusOnTimeS = [LLSystemUtil getTimeS];
                    [task.dataDoc putEvent:@"stimulusOnTime"];
                    [task.dataDoc putEvent:@"stimulusOn" withData:&trial.visualStimIndex];
                    [task.digitalOut outputEventName:@"stimulusOn" withData:frame];
                    [task.digitalOut outputEventName:@"stimType" withData:trial.visualStimType];
                    [task.digitalOut outputEventName:@"visualStimValue" withData:trial.visualStimValue];
                    [task.digitalOut outputEventName:@"visualDurMS" withData:trial.visualDurMS];
                    if (trial.powerMW > 30.0) {
                        [task.digitalOut outputEventName:@"powerStimMW" withData:trial.powerMW];
                    }
                    else {
                        [task.digitalOut outputEventName:@"powerStimUW" withData:trial.powerMW * 1000.0];
                    }
                    [task.digitalOut outputEventName:@"powerDurMS" withData:trial.pulseDurMS];
                    [task.digitalOut outputEventName:@"temporalFreq" withData:self.gabor.temporalFreqHz];
                    [task.digitalOut outputEventName:@"spatialFreq" withData:self.gabor.spatialFreqCPD];
                    [task.digitalOut outputEventName:@"radius" withData:self.gabor.radiusDeg];
                    [task.digitalOut outputEventName:@"sigma" withData:self.gabor.sigmaDeg];
                    [task.digitalOut outputEventName:@"azimuth" withData:self.gabor.azimuthDeg];
                    [task.digitalOut outputEventName:@"elevation" withData:self.gabor.elevationDeg];
                    [task.digitalOut outputEventName:@"orientation" withData:self.gabor.directionDeg];
                    [task.digitalOut outputEventName:@"preStimDurMS" withData:trial.preStimMS];
                    [task.digitalOut outputEventName:@"visualRampDurMS" withData:trial.visualRampDurMS];
                }
                else if (stimuli[index] == self.gabor) {
                    if (trial.visualRampDurMS <= 0) {
                        task.stimulusOnTimeS = [LLSystemUtil getTimeS];
                    }
                    [task.dataDoc putEvent:@"stimulusRampDoneTime"];
                    [task.digitalOut outputEventName:@"rampDone" withData:frame];
               }
            }
            if (stimState & kStimOff && stimuli[index] == self.gabor) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.dataDoc putEvent:@"stimulusOff" withData:&trial.visualStimIndex];
                [task.digitalOut outputEventName:@"stimulusOff" withData:frame];
            }
        }
    }
    if (self.stimFrame >= trial.stimEndFrame) {
        self.stimulusOn = self.abortStimuli = NO;
    }
    else if (self.abortStimuli) {
        self.gabor.enabled = self.rampGabor.enabled = NO;
        self.stimulusOn = self.abortStimuli = NO;
    }
    self.stimFrame = self.stimFrame + 1;
}

- (instancetype)init;
{
    float frameRateHz = task.stimController.frameRateHz;

    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / frameRateHz];

    // Create and initialize the visual stimuli

    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_gabor bindValuesToKeysWithPrefix:@"OPA"];
    _rampGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_rampGabor removeKeysFromBinding:@[kLLTemporalPhaseDegKey, kLLTemporalModulationKey, kLLContrastKey,
                kLLTemporalFreqHzKey, kLLTemporalModulationParamKey]];
    [_rampGabor bindValuesToKeysWithPrefix:@"OPA"];
    self.rampGabor.temporalModulation = kCounterPhase;
    self.rampGabor.temporalPhaseDeg = 0.0;
    task.stimController.view.clearColor = MTLClearColorMake(0.15, 0.15, 0.15, 1.0);
    return self;
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {                          // do nothing if there's already a stimulus going
        return;
    }
    NSMutableArray *enableArray = [NSMutableArray arrayWithObjects:self.gabor, self.rampGabor, nil];
    trial = *pTrial;
    self.abortStimuli = NO;
    self.stimFrame = 0;
    [self.gabor directSetContrast:trial.visualStimValue / 100.0];
    [self.rampGabor directSetContrast:trial.visualStimValue / 100.0];
    [self.rampGabor directSetTemporalFreqHz:1000.0 / trial.visualRampDurMS / 4.0];
    self.rampGabor.onFrame = trial.gaborStartFrame;
    self.rampGabor.offFrame = self.gabor.onFrame = trial.gaborRampEndFrame;
    self.gabor.offFrame = trial.gaborEndFrame;
    self.stimulusOn = YES;
    [task.stimController atomicEnable:enableArray photodiodeFrame:0];
}

- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindGabor;
{
    [self backgroundNormal];
    if (self.gabor != nil) {
        [self.gabor unbindValues];
        self.gabor = nil;                                   // setting to nil releases the current gabor
    }
    if (self.rampGabor != nil) {
        [self.rampGabor unbindValues];
        self.rampGabor = nil;                                   // setting to nil releases the current gabor
    }
}

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

@end
