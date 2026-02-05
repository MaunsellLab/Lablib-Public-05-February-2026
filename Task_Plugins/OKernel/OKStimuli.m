/*
OKStimuli.m
Stimulus generation for OKernel
March 29, 2003 JHRM
*/

#import "OK.h"
#import "OKStimuli.h"

#define kMidGray                0.5
#define kAdjusted(color, power) (kMidGray + (color - kMidGray) / 100.0 * power)

NSString *stimulusMonitorID = @"OKernel Stimulus";

@implementation OKStimuli

long startFrame;                        // count for first frame in stimulus of trial

- (void)backgroundDim;
{
    float idleGray = [[NSUserDefaults standardUserDefaults] floatForKey:kOKIdleGrayKey];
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

// The lab I/O hardware is triggered as soon as possible after the first frame of the stimulus sequence is drawn.
// If we have a photodiode, that will initiate a hardware trigger as soon as the frame is drawn.  If we are using
// a digital output trigger (!trial.syntheticDigitalOutput), we engages that immediately after frame 0 has been
// drawn.  Failing that, we do a programmatic trigger immediately after the first frame is drawn.
//
// For calibration purposes, we always put out the digital hardware trigger if we can, so it can be used to determine
// the latency between the drawing being completed here and the triggering of lab IO (whether by the hardware
// line or the photodiode.

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (!self.stimulusActive) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        [task.dataController startScanOfType:kAnalogOutputType];      // programmatic start, if needed
        startFrame = frame;
    }
    else {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                if (stimuli[index] == self.rampGabor) {
                    self.stimulusOn = YES;
                    [task.behaveMonitor markTargetOn];
                    [task.dataDoc putEvent:@"stimulusOnTime"];
                    [task.dataDoc putEvent:@"stimulusOn" withData:&trial.visualStimIndex];
                    [task.digitalOut outputEventName:@"stimulusOn" withData:frame - startFrame];
                    [task.digitalOut outputEventName:@"stimType" withData:trial.visualStimType];
                    [task.digitalOut outputEventName:@"visualStimValue" withData:trial.visualStimValue];
                    [task.digitalOut outputEventName:@"visualDurMS" withData:trial.visualDurMS];
                    if (trial.meanPowerMW > 30.0) {
                        [task.digitalOut outputEventName:@"powerStimMW" withData:trial.meanPowerMW];
                    }
                    else {
                        [task.digitalOut outputEventName:@"powerStimUW" withData:trial.meanPowerMW * 1000.0];
                    }
                    [task.digitalOut outputEventName:@"powerDurMS" withData:trial.pulseDurMS];
                    [task.digitalOut outputEventName:@"temporalFreq" withData:self.gabor.temporalFreqHz];
                    [task.digitalOut outputEventName:@"spatialFreq" withData:self.gabor.spatialFreqCPD];
                    [task.digitalOut outputEventName:@"radius" withData:self.gabor.radiusDeg];
                    [task.digitalOut outputEventName:@"sigma" withData:self.gabor.sigmaDeg];
                    [task.digitalOut outputEventName:@"azimuth" withData:self.gabor.azimuthDeg];
                    [task.digitalOut outputEventName:@"elevation" withData:self.gabor.elevationDeg];
                    [task.digitalOut outputEventName:@"orientation" withData:self.gabor.directionDeg];
                }
                else if (stimuli[index] == self.gabor) {
                    [task.dataDoc putEvent:@"stimulusRampDoneTime"];
                    [task.digitalOut outputEventName:@"rampDone" withData:frame - startFrame];
                }
            }
            if (stimState & kStimOff && stimuli[index] == self.gabor) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.dataDoc putEvent:@"stimulusOff" withData:&trial.visualStimIndex];
                [task.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                self.stimulusOn = NO;
            }
        }
    }
    if (self.stimFrame >= trial.gaborEndFrame || self.abortStimuli) {
        [task.stimController disable:[NSArray arrayWithObjects:self.gabor, self.rampGabor, nil]];
        [task.dataController stopScanOfType:kAnalogOutputType];                 // stop AO scan
        [task.dataController setAOPowerToMinimum];                              // remove opto power
        self.stimulusActive = self.stimulusOn = NO;                             // only when all done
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
    [_gabor bindValuesToKeysWithPrefix:@"OK"];
    _rampGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_rampGabor bindValuesToKeysWithPrefix:@"OK"];
    self.rampGabor.temporalModulation = kCounterPhase;
    self.rampGabor.temporalPhaseDeg = 0.0;
    task.stimController.view.clearColor = MTLClearColorMake(0.15, 0.15, 0.15, 1.0);
    return self;
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusActive) {                          // do nothing if there's already a stimulus going
        return;
    }
    trial = *pTrial;
    self.abortStimuli = NO;
    self.stimFrame = 0;
    [self.gabor directSetContrast:trial.visualStimValue / 100.0];
    [self.rampGabor directSetContrast:trial.visualStimValue / 100.0];
    // we want to ramp through a quarter cycle (from 0 to full contrast) during visualRampDurMS
    if (trial.visualRampDurMS > 0) {
        [self.rampGabor directSetTemporalFreqHz:1000.0 / trial.visualRampDurMS / 4.0];
    }
    self.rampGabor.onFrame = trial.gaborStartFrame;
    self.rampGabor.offFrame = self.gabor.onFrame = trial.gaborRampEndFrame;
    self.gabor.offFrame = trial.gaborEndFrame;
    self.stimulusActive = YES;
    NSMutableArray *enableArray = [NSMutableArray arrayWithObjects:self.gabor, self.rampGabor, nil];
    [task.stimController atomicEnable:enableArray photodiodeFrame:0];
}

- (void)stopAllStimuli;
{
    if (self.stimulusActive) {
        self.abortStimuli = YES;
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

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
